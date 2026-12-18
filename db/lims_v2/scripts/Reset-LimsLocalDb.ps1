<#
.SYNOPSIS
    Rebuild the LIMS2 development database on LocalDB from the repository scripts.

.DESCRIPTION
    Drops the database (if it exists), runs the generated baseline create script, then every
    script in functions, views, procedures, triggers, security (roles), seed, (optionally) testdata, and finally the DB tests.
    Works only against a LocalDB instance so it can never drop a shared or production database.

.EXAMPLE
    .\Reset-LimsLocalDb.ps1
.EXAMPLE
    .\Reset-LimsLocalDb.ps1 -WithTestData -Verbose
.EXAMPLE
    .\Reset-LimsLocalDb.ps1 -WithTestData -WithVolumeData   # + ~10k receipts / 60k tests for execution plans
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2',
    [switch]$WithTestData,
    [switch]$WithVolumeData,       # volume/*.sql: realistic volume for plan / timing tests (slow, DEV only)
    [switch]$SkipDevSecurity,      # do not issue the dev license / dev users (Set-LimsDevSecurity.ps1)
    [switch]$SkipTests
)

$ErrorActionPreference = 'Stop'

# Safety guard: this script drops databases, so only LocalDB is allowed.
if ($Server -notmatch '^\(localdb\)\\') {
    throw "Refusing to run against '$Server': Reset-LimsLocalDb.ps1 only works on a LocalDB instance."
}
if ($Database -notmatch '^[A-Za-z0-9_]+$') {
    throw "Invalid database name '$Database'."
}
if (-not (Get-Command sqlcmd -ErrorAction SilentlyContinue)) {
    throw 'sqlcmd was not found on PATH.'
}

$dbRoot   = Split-Path -Parent $PSScriptRoot                       # db/lims_v2
$repoRoot = Split-Path -Parent (Split-Path -Parent $dbRoot)        # repository root
$baseline = Join-Path $repoRoot 'docs\new_version\LIMS_V2_Database_Create.sql'
if (-not (Test-Path $baseline)) { throw "Baseline create script not found: $baseline" }

function Invoke-LimsSql {
    param([string[]]$Arguments, [string]$Label)
    # -b: exit code 1 on error, -I: QUOTED_IDENTIFIER ON (filtered indexes), -f 65001: scripts are UTF-8 (Thai labels)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'      # Windows PowerShell 5.1 turns native stderr into terminating errors under 'Stop'
    $output = & sqlcmd -S $Server -E -b -I -f 65001 @Arguments 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    $output | ForEach-Object { Write-Verbose "$_" }
    if ($code -ne 0) {
        $output | ForEach-Object { Write-Host "$_" }
        throw "Failed: $Label (sqlcmd exit code $code)"
    }
    return $output
}

function Invoke-SqlFolder {
    param([string]$Folder)
    $path = Join-Path $dbRoot $Folder
    if (-not (Test-Path $path)) { return 0 }
    $files = @(Get-ChildItem -Path $path -Filter '*.sql' -Recurse -File | Sort-Object FullName)
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($dbRoot.Length + 1)
        Write-Verbose "  $rel"
        Invoke-LimsSql -Arguments @('-d', $Database, '-i', $f.FullName) -Label $rel | Out-Null
    }
    return $files.Count
}

$sw = [Diagnostics.Stopwatch]::StartNew()
Write-Host "Rebuilding [$Database] on $Server"

Write-Host '- drop existing database'
$drop = "IF DB_ID(N'$Database') IS NOT NULL BEGIN ALTER DATABASE [$Database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$Database]; END"
Invoke-LimsSql -Arguments @('-d', 'master', '-Q', $drop) -Label 'drop database' | Out-Null

Write-Host '- baseline (generated create script)'
$out = Invoke-LimsSql -Arguments @('-d', 'master', '-i', $baseline, '-v', "DatabaseName=$Database") -Label 'baseline'
$out | Where-Object { "$_" -like 'LIMS V2 database*' } | ForEach-Object { Write-Host "  $_" }

foreach ($folder in @('functions', 'views', 'procedures', 'triggers', 'security', 'seed')) {
    $n = Invoke-SqlFolder -Folder $folder
    Write-Host ("- {0,-10} {1} file(s)" -f $folder, $n)
}

# license + dev users need the platform encryption, so they are issued by a script, not by seed SQL
if (-not $SkipDevSecurity) {
    & (Join-Path $PSScriptRoot 'Set-LimsDevSecurity.ps1') -Server $Server -Database $Database
}

if ($WithTestData) {
    $n = Invoke-SqlFolder -Folder 'testdata'
    Write-Host ("- {0,-10} {1} file(s)" -f 'testdata', $n)
}

if ($WithVolumeData) {
    $n = Invoke-SqlFolder -Folder 'volume'
    Write-Host ("- {0,-10} {1} file(s)" -f 'volume', $n)
}

if (-not $SkipTests) {
    & (Join-Path $PSScriptRoot 'Test-LimsDb.ps1') -Server $Server -Database $Database
    if ($LASTEXITCODE -ne 0) { Write-Host "Done with test failures in $([int]$sw.Elapsed.TotalSeconds) s"; exit 1 }
}

Write-Host "Done in $([int]$sw.Elapsed.TotalSeconds) s"
exit 0
