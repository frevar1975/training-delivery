#Requires -Version 5.1
[CmdletBinding()]
param(
 [ValidateSet('Read','Simulate')][string]$Mode='Simulate',
 [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
 [string]$ConnectionId,
 [string]$ItemId
)
$ErrorActionPreference='Stop'
if ($Mode -eq 'Simulate') {
 $data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
 $c=Get-Content -LiteralPath (Join-Path $data 'connector-case.json') -Raw | ConvertFrom-Json
 if ($c.source -notlike 'SYNTHETIC*') { throw 'Expected synthetic fixture.' }
 Write-Host $c.source -ForegroundColor Yellow
 $c.acl | Format-Table -AutoSize
 $c.test | Format-Table -AutoSize
 return
}
if (!$Tenant -or $Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.' -or [string]::IsNullOrWhiteSpace($ConnectionId) -or [string]::IsNullOrWhiteSpace($ItemId)) { throw 'Read requires a known authorized lab connection ID, item ID and tenant.' }
if ((Read-Host 'Type READ to query only the authorized lab connector item ACL') -cne 'READ') { throw 'Cancelled.' }
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2
Connect-MgGraph -TenantId $Tenant -Scopes @('ExternalConnection.Read.All','ExternalItem.Read.All') -ContextScope Process -NoWelcome
$ctx=Get-MgContext
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") { throw 'Wrong account/tenant.' }
$base='https://graph.microsoft.com/v1.0/external/connections'
$cid=[uri]::EscapeDataString($ConnectionId); $iid=[uri]::EscapeDataString($ItemId)
$con=Invoke-MgGraphRequest -Method GET -Uri "$base/$cid"
[pscustomobject]@{ConnectionId=$con.id; Name=$con.name; State=$con.state}
$item=Invoke-MgGraphRequest -Method GET -Uri "$base/$cid/items/$iid"
Write-Host "ACL for selected ID only. Item content is not printed." -ForegroundColor Cyan
foreach($entry in @($item.acl)) {
 if($entry){[pscustomobject]@{Type=$entry.type; Value=$entry.value; Access=$entry.accessType; IdentitySource=$entry.identitySource}}
}
Write-Host 'Membership, deny rules, indexing and persona search still need verification; no content or permission changed.' -ForegroundColor Green
