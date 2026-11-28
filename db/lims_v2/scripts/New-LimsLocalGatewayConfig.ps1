<#
.SYNOPSIS
    DEV ONLY - build a local content root for BS-API-Secure/ApiGateway whose ocelot.json points to the
    services running on this machine (dotnet run) instead of the Docker service names.

.DESCRIPTION
    LocalDB cannot be reached from containers, so during the LocalDB period the platform services run on the
    host. The gateway's ocelot.json routes to Docker names (auth_api:8080, bs_core_api:8080 ...). This script
    copies ocelot.json and the appsettings files to db/lims_v2/.local/gateway (git-ignored) with the hosts
    rewritten to localhost and the launchSettings http ports. The platform source is not changed.

    Run the gateway from its project folder (so DotNetEnv loads its .env) with the generated content root:
      cd BS-API-Secure\ApiGateway
      dotnet run --launch-profile http -- --contentRoot ..\..\db\lims_v2\.local\gateway

.EXAMPLE
    .\New-LimsLocalGatewayConfig.ps1
#>
[CmdletBinding()]
param(
    # Docker service name -> local http port of its launch profile
    [hashtable]$PortMap = @{
        auth_api                 = 5102   # BS-API-Secure/Authentication
        bs_core_api              = 5083   # BS-API-Core/ApiCore
        bs_notification          = 5002   # BS-Notification/Notification
        bs_import_export_manager = 5257   # BS-Import-Export-Manager
    }
)

$ErrorActionPreference = 'Stop'

$dbRoot   = Split-Path -Parent $PSScriptRoot
$repoRoot = Split-Path -Parent (Split-Path -Parent $dbRoot)
$gateway  = Join-Path $repoRoot 'BS-API-Secure\ApiGateway'
$outDir   = Join-Path $dbRoot '.local\gateway'

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
foreach ($f in @('appsettings.json', 'appsettings.Development.json')) {
    Copy-Item -Path (Join-Path $gateway $f) -Destination (Join-Path $outDir $f) -Force
}

$ocelot = Get-Content -Raw -Encoding UTF8 -Path (Join-Path $gateway 'ocelot.json') | ConvertFrom-Json
$unmapped = @{}
foreach ($route in $ocelot.Routes) {
    foreach ($hp in $route.DownstreamHostAndPorts) {
        if ($PortMap.ContainsKey($hp.Host)) {
            $hp.Port = $PortMap[$hp.Host]
            $hp.Host = 'localhost'
        } elseif ($hp.Host -ne 'localhost') {
            $unmapped[$hp.Host] = $true
        }
    }
}
$ocelot | ConvertTo-Json -Depth 20 | Set-Content -Encoding UTF8 -Path (Join-Path $outDir 'ocelot.json')

Write-Host "Local gateway content root: $outDir"
if ($unmapped.Count) { Write-Host ("Not mapped (left as is): " + (($unmapped.Keys | Sort-Object) -join ', ')) }
