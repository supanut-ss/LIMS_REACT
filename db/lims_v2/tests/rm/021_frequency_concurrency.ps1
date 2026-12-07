<#
.SYNOPSIS
    lab.usp_lab_frequency_register under concurrent receipts of the same scope: one "first", no lost count, unique seq_in_year.

.DESCRIPTION
    Creates a test item / supplier / warehouse (committed), starts $Sessions sqlcmd processes at the same time; each
    creates $Calls receipts of the same scope and create day and registers them in its own transaction. Then checks:
    Y counter lot_count = all receipts, seq_in_year = 1..N without gaps or duplicates, first lot = the lowest lot number
    (same create day, none QC-received). Everything is removed afterwards. Exit code 0 = pass.
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2',
    [int]$Sessions = 6,
    [int]$Calls = 20
)
$ErrorActionPreference = 'Stop'

function Invoke-Q([string]$Query) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $out = & sqlcmd -S $Server -E -b -I -d $Database -h -1 -W -Q "SET NOCOUNT ON; $Query" 2>&1
    $code = $LASTEXITCODE; $ErrorActionPreference = $prev
    if ($code -ne 0) { throw "sqlcmd failed: $($out -join ' ')" }
    return @($out | Where-Object { "$_".Trim() -ne '' } | ForEach-Object { "$_".Trim() })
}

$cleanup = @"
DECLARE @item int = (SELECT item_id FROM mst.t_mst_item WHERE item_number = N'ZT-FQC');
DELETE lab.t_lab_frequency_counter WHERE scope_key LIKE CONCAT('P:', @item, ':%');
DELETE lab.t_lab_receipt WHERE item_id = @item;
DELETE mst.t_mst_item WHERE item_id = @item;
DELETE mst.t_mst_partner WHERE partner_code = N'ZT-FQC';
DELETE mst.t_mst_location WHERE location_code = N'ZT-FQC';
"@
$work = Join-Path ([IO.Path]::GetTempPath()) ("lims_freq_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    Invoke-Q ($cleanup + @"
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-FQC', N'zt', 'RM', N'zt');
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('SUPPLIER', N'ZT-FQC', N'zt', N'zt');
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-FQC', N'zt', 'RM', N'zt');
"@) | Out-Null

    $procs = @()
    for ($s = 1; $s -le $Sessions; $s++) {
        $script = Join-Path $work "s$s.sql"
        @"
SET NOCOUNT ON; SET XACT_ABORT ON;
DECLARE @item int = (SELECT item_id FROM mst.t_mst_item WHERE item_number = N'ZT-FQC');
DECLARE @sup int = (SELECT partner_id FROM mst.t_mst_partner WHERE partner_code = N'ZT-FQC');
DECLARE @wh int = (SELECT location_id FROM mst.t_mst_location WHERE location_code = N'ZT-FQC');
DECLARE @i int = 1, @id bigint;
WHILE @i <= $Calls
BEGIN
    SET @id = NEXT VALUE FOR lab.seq_receipt_id;
    BEGIN TRANSACTION;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, partner_id, location_id, lot_number, receive_date, create_by, create_date)
    VALUES (@id, CONCAT(N'ZT-FQC-', @id), 'RM', @item, @sup, @wh, CONCAT(N'S$s-', RIGHT(CONCAT('000', @i), 3)), '2026-05-04', N'zt', '2026-05-04T10:00:00');
    EXEC lab.usp_lab_frequency_register @id;
    COMMIT TRANSACTION;
    SET @i += 1;
END
"@ | Set-Content -Path $script -Encoding ASCII
        $procs += Start-Process -FilePath 'sqlcmd' -PassThru -NoNewWindow `
            -ArgumentList @('-S', "`"$Server`"", '-E', '-b', '-I', '-l', '30', '-d', $Database, '-i', "`"$script`"") `
            -RedirectStandardOutput (Join-Path $work "out$s.txt") -RedirectStandardError (Join-Path $work "err$s.txt")
        $null = $procs[-1].Handle
    }
    $procs | Wait-Process -Timeout 120 -ErrorAction SilentlyContinue
    $running = @($procs | Where-Object { -not $_.HasExited })
    if ($running.Count) {
        # how far did the stuck processes get, and what does the server see of the sqlcmd sessions?
        $done = for ($s = 1; $s -le $Sessions; $s++) {
            if (-not $procs[$s - 1].HasExited) {
                $n = @(Invoke-Q "SELECT COUNT(*) FROM lab.t_lab_receipt WHERE lot_number LIKE N'S$s-%';")[0]
                "session $s (pid $($procs[$s - 1].Id)): $n of $Calls receipts committed"
            }
        }
        $srv = Invoke-Q ("SELECT CONCAT(s.session_id, ' ', s.status, ' db=', DB_NAME(s.database_id), ' open_tran=', s.open_transaction_count, " +
                         "' last_end=', CONVERT(varchar(23), s.last_request_end_time, 121), ' req=', ISNULL(r.status, '-'), ' wait=', ISNULL(r.wait_type, '-')) " +
                         "FROM sys.dm_exec_sessions s LEFT JOIN sys.dm_exec_requests r ON r.session_id = s.session_id " +
                         "WHERE s.program_name LIKE 'SQLCMD%' AND s.session_id <> @@SPID;")
        $running | Stop-Process -Force -ErrorAction SilentlyContinue
        throw "$($running.Count) session(s) did not finish in 120 s | $($done -join '; ') | server: $(if ($srv) { $srv -join '; ' } else { 'no sqlcmd session' })"
    }
    $bad = @($procs | Where-Object { $_.ExitCode -ne 0 })
    if ($bad.Count) { throw "$($bad.Count) session(s) failed: $((Get-ChildItem $work -Filter '*.txt' | Get-Content) -join ' ')" }

    $total = $Sessions * $Calls
    $res = @(Invoke-Q @"
DECLARE @item int = (SELECT item_id FROM mst.t_mst_item WHERE item_number = N'ZT-FQC');
SELECT CONCAT(
  (SELECT COUNT(*) FROM lab.t_lab_receipt WHERE item_id = @item), '|',
  (SELECT lot_count FROM lab.t_lab_frequency_counter WHERE scope_key LIKE CONCAT('P:', @item, ':%') AND period_type = 'Y'), '|',
  (SELECT COUNT(DISTINCT seq_in_year) FROM lab.t_lab_receipt WHERE item_id = @item), '|',
  (SELECT MIN(seq_in_year) FROM lab.t_lab_receipt WHERE item_id = @item), '|',
  (SELECT MAX(seq_in_year) FROM lab.t_lab_receipt WHERE item_id = @item), '|',
  (SELECT first_lot_number FROM lab.t_lab_frequency_counter WHERE scope_key LIKE CONCAT('P:', @item, ':%') AND period_type = 'Y'), '|',
  (SELECT MIN(lot_number) FROM lab.t_lab_receipt WHERE item_id = @item), '|',
  (SELECT COUNT(*) FROM lab.t_lab_frequency_counter WHERE scope_key LIKE CONCAT('P:', @item, ':%') AND period_type = 'Y'));
"@)
    $p = "$($res[0])".Split('|')
    $errors = @()
    if ([int]$p[0] -ne $total) { $errors += "receipts $($p[0]), expected $total" }
    if ([int]$p[1] -ne $total) { $errors += "Y lot_count $($p[1]), expected $total (lost count)" }
    if ([int]$p[2] -ne $total -or [int]$p[3] -ne 1 -or [int]$p[4] -ne $total) { $errors += "seq_in_year distinct $($p[2]) min $($p[3]) max $($p[4]), expected 1..$total" }
    if ($p[5] -ne $p[6]) { $errors += "first lot $($p[5]), expected lowest lot $($p[6])" }
    if ([int]$p[7] -ne 1) { $errors += "$($p[7]) Y counter rows for one scope / period" }
    if ($errors.Count) { Write-Host "raw: $($res -join " ~ ")"; Write-Host ($errors -join "`n"); exit 1 }
    Write-Host "PASS rm/021_frequency_concurrency ($Sessions sessions x $Calls receipts, first = $($p[5]))"
    exit 0
}
finally {
    try { Invoke-Q $cleanup | Out-Null } catch { Write-Host "cleanup failed: $_" }
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
