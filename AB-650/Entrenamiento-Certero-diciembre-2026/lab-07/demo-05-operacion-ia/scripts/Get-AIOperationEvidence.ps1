#Requires -Version 5.1
[CmdletBinding()]
param([ValidateSet('ReadHealth','Simulate')][string]$Mode='Simulate',[ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant)
$ErrorActionPreference='Stop'
if ($Mode -eq 'Simulate') {
 $data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
 $c=Get-Content -LiteralPath (Join-Path $data 'agents-case.json') -Raw | ConvertFrom-Json
 if ($c.source -notlike 'SYNTHETIC*') {throw 'Expected synthetic fixture.'}
 Write-Host $c.source -ForegroundColor Yellow
 $c.usage | Format-Table -AutoSize
 Write-Host 'Separate adoption, consumption and service health. Pending is not zero; no live billing data.'
 return
}
if (!$Tenant -or $Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') {throw 'ReadHealth requires authorized tenant.'}
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2
Connect-MgGraph -TenantId $Tenant -Scopes 'ServiceHealth.Read.All' -ContextScope Process -NoWelcome
$ctx=Get-MgContext
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") {throw 'Wrong account/tenant.'}
$uri='https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/healthOverviews'
$n=0
do {
 $r=Invoke-MgGraphRequest -Method GET -Uri $uri
 foreach($s in @($r.value)){if($s){$n++;[pscustomobject]@{Service=$s.service; Status=$s.status}}}
 $uri=$r.'@odata.nextLink'
} while($uri)
if (!$n){Write-Warning 'No health rows returned; verify licensing and portal. Not a healthy status.'}
Write-Host 'Service health only. Use admin Usage and Cost Management for adoption/credits; not inferred from service health.'
