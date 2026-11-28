# Re-script schema [sec] from the WCS database (BS-Platform) with SMO, in dependency order:
# sequences -> tables -> foreign keys -> functions -> views -> stored procedures.
# Read-only: SMO scripting only reads metadata. No data is exported.
#
# Usage (credential is prompted, never stored in the repo):
#   .\script_sec_from_wcs.ps1 -Server 10.10.60.44 -Database WCS -OutFile .\sec_schema_from_WCS.sql
# Then regenerate the create script:
#   python gen_lims_v2_ddl.py sec_schema_from_WCS.sql ..\LIMS_V2_Database_Create.sql ..\LIMS_V2_Data_Dictionary.md
param(
  [Parameter(Mandatory)] [string]$Server,
  [string]$Database = 'WCS',
  [Parameter(Mandatory)] [string]$OutFile,
  [System.Management.Automation.PSCredential]$Credential = (Get-Credential -Message "SQL login for $Server")
)
[void][Reflection.Assembly]::LoadWithPartialName('Microsoft.SqlServer.Smo')
[void][Reflection.Assembly]::LoadWithPartialName('Microsoft.SqlServer.ConnectionInfo')
$conn = New-Object Microsoft.SqlServer.Management.Common.ServerConnection($Server, $Credential.UserName, $Credential.GetNetworkCredential().Password)
$conn.ApplicationIntent = 'ReadOnly'
$db = (New-Object Microsoft.SqlServer.Management.Smo.Server($conn)).Databases[$Database]

$opt = New-Object Microsoft.SqlServer.Management.Smo.ScriptingOptions
$opt.SchemaQualify = $true; $opt.ExtendedProperties = $true; $opt.NoCollation = $true; $opt.ScriptBatchTerminator = $true
$tblOpt = New-Object Microsoft.SqlServer.Management.Smo.ScriptingOptions
$tblOpt.SchemaQualify = $true; $tblOpt.DriPrimaryKey = $true; $tblOpt.DriUniqueKeys = $true; $tblOpt.DriChecks = $true
$tblOpt.DriDefaults = $true; $tblOpt.DriIndexes = $true; $tblOpt.Indexes = $true; $tblOpt.ClusteredIndexes = $true
$tblOpt.NonClusteredIndexes = $true; $tblOpt.Triggers = $true; $tblOpt.ExtendedProperties = $true; $tblOpt.NoCollation = $true

$sb = New-Object System.Text.StringBuilder
function Out-Lines($lines) { foreach ($l in $lines) { [void]$sb.AppendLine($l); [void]$sb.AppendLine('GO') } }
function Add-Section($coll, $title) {
  $items = @($coll | Where-Object { $_.Schema -eq 'sec' -and -not $_.IsSystemObject } | Sort-Object Name)
  [void]$sb.AppendLine("/* ==================== $title ($($items.Count)) ==================== */")
  foreach ($o in $items) { [void]$sb.AppendLine("-- ---- [sec].[$($o.Name)]"); Out-Lines $o.Script($opt); [void]$sb.AppendLine() }
}

[void]$sb.AppendLine('CREATE SCHEMA [sec];'); [void]$sb.AppendLine('GO')
$seqs = @($db.Sequences | Where-Object { $_.Schema -eq 'sec' } | Sort-Object Name)
[void]$sb.AppendLine("/* ==================== Sequences ($($seqs.Count)) ==================== */")
foreach ($s in $seqs) { Out-Lines $s.Script() }

$tables = @($db.Tables | Where-Object { $_.Schema -eq 'sec' } | Sort-Object Name)
[void]$sb.AppendLine("/* ==================== Tables ($($tables.Count)) ==================== */")
$fks = New-Object System.Collections.Generic.List[string]
foreach ($t in $tables) {
  [void]$sb.AppendLine("-- ---- [sec].[$($t.Name)]"); Out-Lines $t.Script($tblOpt)
  foreach ($fk in $t.ForeignKeys) { foreach ($l in $fk.Script()) { $fks.Add($l) } }
  [void]$sb.AppendLine()
}
[void]$sb.AppendLine("/* ==================== Foreign keys ($($fks.Count)) ==================== */")
Out-Lines $fks
Add-Section $db.UserDefinedFunctions 'Functions'
Add-Section $db.Views 'Views'
Add-Section $db.StoredProcedures 'Stored procedures'
[IO.File]::WriteAllText($OutFile, $sb.ToString(), (New-Object Text.UTF8Encoding($false)))
"written $OutFile"
