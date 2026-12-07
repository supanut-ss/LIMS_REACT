<#
.SYNOPSIS
    Phase 5 DoD: every queue view uses its filtered index (actual execution plan of the page query AND of the count) and
    a grid page of 50 rows + COUNT(*) stays within the provisional DB target (50 ms, plan section 3) on the generated
    volume; the scoped queue procedure lab.usp_lab_queue_get meets the same target.

.DESCRIPTION
    Needs the volume data (Reset-LimsLocalDb.ps1 -WithVolumeData); without it the test is skipped (exit code 2).
    For each queue view: the query a BSDataGrid page sends (TOP 50 in the queue's default order) and COUNT(*), each run with
    SET STATISTICS XML ON; both actual plans must use the expected filtered index. Times are the best of 3 warm runs
    (LocalDB on a developer machine: this catches scans and missing indexes, not production performance).
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2',
    [int]$TargetMs = 50,
    [int]$MinReceipts = 5000
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Data

$cs = "Server=$Server;Database=$Database;Integrated Security=True;TrustServerCertificate=True;Application Name=lims-plan-test"
$cn = New-Object System.Data.SqlClient.SqlConnection $cs
$cn.Open()
function New-Cmd([string]$sql) { $c = $cn.CreateCommand(); $c.CommandText = $sql; $c.CommandTimeout = 60; return $c }
function Get-Plan([string]$sql) {
    # actual plan of one statement
    $rd = (New-Cmd "SET STATISTICS XML ON; $sql; SET STATISTICS XML OFF;").ExecuteReader()
    $plan = ''
    do { while ($rd.Read()) { if ($rd.GetName(0) -eq 'Microsoft SQL Server 2005 XML Showplan') { $plan = $rd.GetString(0) } } } while ($rd.NextResult())
    $rd.Close()
    return $plan
}
function Get-BestMs([scriptblock]$run) {
    $best = [double]::MaxValue
    for ($i = 0; $i -lt 4; $i++) {      # first run warms the cache, best of the next 3
        $sw = [Diagnostics.Stopwatch]::StartNew(); & $run; $sw.Stop()
        if ($i -gt 0 -and $sw.Elapsed.TotalMilliseconds -lt $best) { $best = $sw.Elapsed.TotalMilliseconds }
    }
    return $best
}
function Invoke-Drain([System.Data.SqlClient.SqlCommand]$c) { $r = $c.ExecuteReader(); do { while ($r.Read()) {} } while ($r.NextResult()); $r.Close() }

try {
    $receipts = [int](New-Cmd "SELECT COUNT(*) FROM lab.t_lab_receipt").ExecuteScalar()
    if ($receipts -lt $MinReceipts) {
        Write-Host "no volume data ($receipts receipts < $MinReceipts) - run Reset-LimsLocalDb.ps1 -WithVolumeData"
        exit 2
    }

    $queues = @(
        @{ q = 'WH_RECEIVE';    view = 'lab.v_lab_queue_wh_receive';    order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'WH_SUPERVISOR'; view = 'lab.v_lab_queue_wh_supervisor'; order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'QC_CENTER';     view = 'lab.v_lab_queue_qc_center';     order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'QMR';           view = 'lab.v_lab_queue_qmr';           order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'TESTER';        view = 'lab.v_lab_queue_tester';        order = 'due_date, create_date, test_id'; index = 'IX_t_lab_test_queue' },
        @{ q = 'REVIEWER';      view = 'lab.v_lab_queue_reviewer';      order = 'due_date, create_date, test_id'; index = 'IX_t_lab_test_queue' },
        @{ q = 'SUPERVISOR';    view = 'lab.v_lab_queue_supervisor';    order = 'due_date, create_date, test_id'; index = 'IX_t_lab_test_queue' },
        @{ q = 'QC_SUPERVISOR'; view = 'lab.v_lab_queue_coa_review';    order = 'receive_date, receipt_number'; index = 'IX_t_lab_document_review_queue' },
        # phase 6 (volume/020_volume_bulk_fg.sql)
        @{ q = 'BULK_PROD_RECEIVE';    view = 'lab.v_lab_queue_bulk_prod_receive';    order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'BULK_PROD_SUPERVISOR'; view = 'lab.v_lab_queue_bulk_prod_supervisor'; order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'BULK_QC_CENTER';       view = 'lab.v_lab_queue_bulk_qc_center';       order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'BULK_QMR';             view = 'lab.v_lab_queue_bulk_qmr';             order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'FG_PROD_RECEIVE';      view = 'lab.v_lab_queue_fg_prod_receive';      order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'FG_PROD_SUPERVISOR';   view = 'lab.v_lab_queue_fg_prod_supervisor';   order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'FG_QC_CENTER';         view = 'lab.v_lab_queue_fg_qc_center';         order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'FG_QMR';               view = 'lab.v_lab_queue_fg_qmr';               order = 'receive_date, receipt_number'; index = 'IX_t_lab_receipt_queue' },
        @{ q = 'PC_TEST';              view = 'lab.v_lab_queue_pc_test';              order = 'due_date, create_date, test_id'; index = 'IX_t_lab_test_queue' },
        @{ q = 'PC_APPROVAL';          view = 'lab.v_lab_queue_pc_approval';          order = 'due_date, create_date, test_id'; index = 'IX_t_lab_test_queue' }
    )
    $errors = @(); $report = @()
    foreach ($x in $queues) {
        $page = "SELECT TOP (50) * FROM $($x.view) ORDER BY $($x.order)"
        $count = "SELECT COUNT(*) FROM $($x.view)"
        $pattern = 'Index="\[' + $x.index + '\]"'
        $pageOk = (Get-Plan $page) -match $pattern
        $countOk = (Get-Plan $count) -match $pattern
        if (-not $pageOk)  { $errors += "$($x.view): page plan does not use $($x.index)" }
        if (-not $countOk) { $errors += "$($x.view): count plan does not use $($x.index)" }
        $open = [int](New-Cmd $count).ExecuteScalar()
        $viewMs = Get-BestMs { Invoke-Drain (New-Cmd "$page; $count;") }
        if ($viewMs -gt $TargetMs) { $errors += ("{0}: {1:N1} ms > {2} ms" -f $x.view, $viewMs, $TargetMs) }
        # the scoped procedure as the grid calls it: ADMIN (all locations) and a mapped user
        $spMs = @{}
        foreach ($user in @('dev_admin', $(if ($x.q -like 'BULK_*' -or $x.q -like 'FG_*' -or $x.q -like 'PC_*') { 'dev_prod_supervisor' } else { 'dev_wh_receiver' }))) {
            $spMs[$user] = Get-BestMs {
                $c = New-Cmd 'lab.usp_lab_queue_get'; $c.CommandType = [System.Data.CommandType]::StoredProcedure
                [void]$c.Parameters.AddWithValue('@in_vchQueue', $x.q); [void]$c.Parameters.AddWithValue('@in_vchUserId', $user)
                [void]$c.Parameters.AddWithValue('@in_intPageSize', 50)
                $e = $c.Parameters.Add('@out_intErrorCode', [System.Data.SqlDbType]::Int); $e.Direction = 'Output'
                Invoke-Drain $c
                if ($e.Value -ne 0) { throw "usp_lab_queue_get $($x.q) as $user returned error $($e.Value)" }
            }
            if ($spMs[$user] -gt $TargetMs) { $errors += ("usp_lab_queue_get {0} as {1}: {2:N1} ms > {3} ms" -f $x.q, $user, $spMs[$user], $TargetMs) }
        }
        $report += ("{0,-30} open {1,5}  view {2,5:N1} ms  sp admin {3,5:N1} ms  sp scoped {4,5:N1} ms  index page/count {5}/{6}" -f
                    $x.view, $open, $viewMs, $spMs['dev_admin'], $spMs[($spMs.Keys | Where-Object { $_ -ne 'dev_admin' } | Select-Object -First 1)], $(if ($pageOk) { 'yes' } else { 'NO' }), $(if ($countOk) { 'yes' } else { 'NO' }))
    }
    $report | ForEach-Object { Write-Host $_ }
    if ($errors.Count) { $errors | ForEach-Object { Write-Host $_ }; exit 1 }
    Write-Host "PASS rm/060_queue_plans ($receipts receipts, $($queues.Count) queues, target $TargetMs ms)"
    exit 0
}
finally { $cn.Close() }
