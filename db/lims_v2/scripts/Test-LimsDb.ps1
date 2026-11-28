<#
.SYNOPSIS
    Run the LIMS2 database tests (db/lims_v2/tests/**/*.sql).

.DESCRIPTION
    Each test file raises an error (severity 16) when an assertion fails and prints 'PASS ...' otherwise.
    All files are run; the script exits with code 1 if any of them failed.
    Read-only by convention: tests must not leave data behind (use a transaction and roll it back).

.EXAMPLE
    .\Test-LimsDb.ps1
.EXAMPLE
    .\Test-LimsDb.ps1 -Filter lab
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2',
    [string]$Filter = ''
)

$ErrorActionPreference = 'Stop'

$dbRoot = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path $dbRoot 'tests'
$files = @(Get-ChildItem -Path $testRoot -Filter '*.sql' -Recurse -File |
           Where-Object { $_.FullName -like "*$Filter*" } | Sort-Object FullName)

if ($files.Count -eq 0) { Write-Host "No test files found under $testRoot (filter '$Filter')."; exit 1 }

Write-Host "Running $($files.Count) test file(s) on [$Database]"
$failed = 0
foreach ($f in $files) {
    $rel = $f.FullName.Substring($testRoot.Length + 1)
    $ErrorActionPreference = 'Continue'      # Windows PowerShell 5.1 turns native stderr into terminating errors under 'Stop'
    $output = & sqlcmd -S $Server -E -b -I -d $Database -i $f.FullName 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -eq 0) {
        Write-Host "  PASS  $rel"
        $output | ForEach-Object { Write-Verbose "        $_" }
    } else {
        $failed++
        Write-Host "  FAIL  $rel"
        $output | ForEach-Object { Write-Host "        $_" }
    }
}

if ($failed -gt 0) { Write-Host "$failed of $($files.Count) test file(s) failed."; exit 1 }
Write-Host "All $($files.Count) test file(s) passed."
exit 0
