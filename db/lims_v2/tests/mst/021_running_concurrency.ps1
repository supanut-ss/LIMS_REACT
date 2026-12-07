<#
.SYNOPSIS
    mst.usp_mst_running_next under concurrent callers: every number is unique and the counter has no gap.

.DESCRIPTION
    Defines a test running type (committed, so other sessions see it), starts $Sessions sqlcmd processes at the
    same time, each drawing $Calls numbers in its own autocommit calls, then checks that all
    $Sessions x $Calls numbers are distinct and the counter equals the total. The test type is removed afterwards.
    Called by Test-LimsDb.ps1; exit code 0 = pass.
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2',
    [int]$Sessions = 8,
    [int]$Calls = 50
)

$ErrorActionPreference = 'Stop'
$type = 'ZT_CONCURRENT'

function Invoke-Q([string]$Query) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $out = & sqlcmd -S $Server -E -b -I -d $Database -h -1 -W -Q "SET NOCOUNT ON; $Query" 2>&1
    $code = $LASTEXITCODE; $ErrorActionPreference = $prev
    if ($code -ne 0) { throw "sqlcmd failed: $($out -join ' ')" }
    return @($out | Where-Object { "$_".Trim() -ne '' } | ForEach-Object { "$_".Trim() })
}

$cleanup = "DELETE mst.t_com_running WHERE running_type = '$type'; DELETE mst.t_com_config WHERE config_key = 'RUNNING.$type';"
$work = Join-Path ([IO.Path]::GetTempPath()) ("lims_running_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    Invoke-Q ($cleanup + " INSERT mst.t_com_config (config_key, config_value, create_by) VALUES ('RUNNING.$type', N'C{0000000}', N'test');") | Out-Null

    $script = Join-Path $work 'draw.sql'
    @"
SET NOCOUNT ON;
DECLARE @i int = 0, @n nvarchar(50);
WHILE @i < $Calls
BEGIN
    EXEC mst.usp_mst_running_next '$type', NULL, @n OUTPUT;
    PRINT @n;
    SET @i += 1;
END
"@ | Set-Content -Path $script -Encoding ASCII

    $procs = @()
    for ($s = 1; $s -le $Sessions; $s++) {
        $outFile = Join-Path $work "out_$s.txt"
        $errFile = Join-Path $work "err_$s.txt"
        $procs += Start-Process -FilePath 'sqlcmd' -PassThru -NoNewWindow `
            -ArgumentList @('-S', "`"$Server`"", '-E', '-b', '-I', '-l', '30', '-d', $Database, '-i', "`"$script`"") `
            -RedirectStandardOutput $outFile -RedirectStandardError $errFile
        $null = $procs[-1].Handle      # keep the handle, otherwise ExitCode is empty after the process ended
    }
    $procs | Wait-Process -Timeout 120 -ErrorAction SilentlyContinue
    $running = @($procs | Where-Object { -not $_.HasExited })
    if ($running.Count) {
        # report what the sessions wait on before giving up (blocking chain / deadlock victim), the sqlcmd sessions the
        # server sees, and how far each stuck process got (numbers printed so far)
        $diag = Invoke-Q ("SELECT CONCAT(r.session_id, ' ', r.status, ' ', r.wait_type, ' blocked_by=', r.blocking_session_id) " +
                          "FROM sys.dm_exec_requests r WHERE r.database_id = DB_ID() AND r.session_id <> @@SPID;")
        $sessions = Invoke-Q "SELECT CONCAT(COUNT(*), ' sqlcmd session(s) connected') FROM sys.dm_exec_sessions WHERE program_name LIKE 'SQLCMD%' AND session_id <> @@SPID;"
        $progress = for ($s = 1; $s -le $Sessions; $s++) {
            if (-not $procs[$s - 1].HasExited) { "session $s printed $(@(Get-Content (Join-Path $work "out_$s.txt") -ErrorAction SilentlyContinue).Count) line(s)" }
        }
        $running | Stop-Process -Force -ErrorAction SilentlyContinue
        throw "$($running.Count) session(s) still running after 120 s: $($diag -join '; ') | $($sessions -join ' ') | $($progress -join '; ')"
    }
    $bad = @($procs | Where-Object { $_.ExitCode -ne 0 })
    if ($bad.Count) {
        $detail = (Get-ChildItem $work -Filter '*_*.txt' | Get-Content | Where-Object { $_ -notmatch '^C\d{7}$' }) -join ' '
        throw "$($bad.Count) session(s) failed: $detail"
    }

    $numbers = @(Get-ChildItem $work -Filter 'out_*.txt' | Get-Content | Where-Object { $_ -match '^C\d{7}$' })
    $expected = $Sessions * $Calls
    $distinct = @($numbers | Sort-Object -Unique).Count
    $rows = @(Invoke-Q "SELECT last_running FROM mst.t_com_running WHERE running_type = '$type' AND working_date = '-';")
    $counter = [int]"$($rows[0])"
    $max = ($numbers | ForEach-Object { [int]$_.Substring(1) } | Measure-Object -Maximum).Maximum

    $errors = @()
    if ($numbers.Count -ne $expected) { $errors += "expected $expected numbers, got $($numbers.Count)" }
    if ($distinct -ne $numbers.Count) { $errors += "duplicates: $($numbers.Count - $distinct)" }
    if ($counter -ne $expected) { $errors += "counter $counter, expected $expected" }
    if ($max -ne $expected) { $errors += "highest number $max, expected $expected (gap)" }
    if ($errors.Count) { Write-Host ($errors -join "`n"); exit 1 }
    Write-Host "PASS mst/021_running_concurrency ($Sessions sessions x $Calls calls, $distinct distinct)"
    exit 0
}
finally {
    try { Invoke-Q $cleanup | Out-Null } catch { Write-Host "cleanup failed: $_" }
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
