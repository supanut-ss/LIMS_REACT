<#
.SYNOPSIS
    lab.fn_lab_period_key against .NET - the function legacy used (QCCenter: GetWeekOfYear(date, FirstDay, Monday)).

.DESCRIPTION
    Asks LIMS2 for the Y / M / W / D / S keys of every day from 2015-01-01 to 2035-12-31 (with SET DATEFIRST 3 and
    LANGUAGE Thai to prove the function does not depend on session settings) and compares them with the keys built from
    .NET: the invariant (Gregorian) calendar and the th-TH culture calendar (ThaiBuddhistCalendar, which legacy gets when
    the client culture is Thai) must both give the same week numbers. Exit code 0 = pass.
#>
[CmdletBinding()]
param(
    [string]$Server = '(localdb)\MSSQLLocalDB',
    [string]$Database = 'LIMS2'
)
$ErrorActionPreference = 'Stop'

$query = @"
SET NOCOUNT ON; SET DATEFIRST 3; SET LANGUAGE Thai;
WITH d AS (SELECT CAST('2015-01-01' AS date) AS dt UNION ALL SELECT DATEADD(day, 1, dt) FROM d WHERE dt < '2035-12-31')
SELECT CONCAT(CONVERT(char(10), d.dt, 23), '|', y.period_key, '|', m.period_key, '|', w.period_key, '|', dd.period_key, '|', s.period_key)
FROM d
CROSS APPLY lab.fn_lab_period_key('Y', d.dt) y CROSS APPLY lab.fn_lab_period_key('M', d.dt) m
CROSS APPLY lab.fn_lab_period_key('W', d.dt) w CROSS APPLY lab.fn_lab_period_key('D', d.dt) dd
CROSS APPLY lab.fn_lab_period_key('S', d.dt) s
OPTION (MAXRECURSION 0);
"@
$prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
$rows = & sqlcmd -S $Server -E -b -I -d $Database -h -1 -W -Q $query 2>&1
$code = $LASTEXITCODE; $ErrorActionPreference = $prev
if ($code -ne 0) { Write-Host ($rows -join "`n"); exit 1 }
$rows = @($rows | Where-Object { "$_" -match '^\d{4}-\d{2}-\d{2}\|' })

$inv = [Globalization.CultureInfo]::InvariantCulture.Calendar
$thai = (New-Object Globalization.CultureInfo('th-TH')).Calendar
$errors = New-Object System.Collections.Generic.List[string]
foreach ($r in $rows) {
    $p = "$r".Split('|')
    $dt = [datetime]::ParseExact($p[0], 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $wk = $inv.GetWeekOfYear($dt, [Globalization.CalendarWeekRule]::FirstDay, [DayOfWeek]::Monday)
    $wkThai = $thai.GetWeekOfYear($dt, [Globalization.CalendarWeekRule]::FirstDay, [DayOfWeek]::Monday)
    $expect = @($dt.ToString('yyyy', [Globalization.CultureInfo]::InvariantCulture),
                $dt.ToString('yyyy-MM', [Globalization.CultureInfo]::InvariantCulture),
                ('{0}-W{1:00}' -f $dt.Year, $wk),
                $dt.ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture),
                $dt.ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture))
    if ($wk -ne $wkThai) { $errors.Add("$($p[0]): invariant week $wk <> th-TH week $wkThai") }
    for ($i = 0; $i -lt 5; $i++) {
        if ($p[$i + 1] -ne $expect[$i]) { $errors.Add("$($p[0]) $('YMWDS'[$i]): SQL '$($p[$i + 1])' <> .NET '$($expect[$i])'") }
    }
}
$expectedDays = ([datetime]'2035-12-31' - [datetime]'2015-01-01').Days + 1
if ($rows.Count -ne $expectedDays) { $errors.Add("expected $expectedDays days, got $($rows.Count)") }
if ($errors.Count) { $errors | Select-Object -First 20 | ForEach-Object { Write-Host $_ }; Write-Host "$($errors.Count) difference(s)"; exit 1 }
Write-Host "PASS lab/020_period_key ($($rows.Count) days, 5 period types, invariant and th-TH calendars)"
exit 0
