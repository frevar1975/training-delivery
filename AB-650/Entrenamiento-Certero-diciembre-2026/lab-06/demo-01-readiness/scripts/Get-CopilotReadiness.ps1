#Requires -Version 5.1
[CmdletBinding()]
param(
 [ValidateSet('Read','Simulate')][string]$Mode='Simulate',
 [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
 [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$TestAlias
)
$ErrorActionPreference='Stop'
if ($Mode -eq 'Simulate') {
 $data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
 $c=Get-Content -LiteralPath (Join-Path $data 'copilot-readiness.json') -Raw | ConvertFrom-Json
 if ($c.source -notlike 'SYNTHETIC*') { throw 'Expected synthetic fixture.' }
 Write-Host $c.source -ForegroundColor Yellow
 $c.users | Format-Table -AutoSize
 Write-Host $c.decision
 return
}
if (!$Tenant -or !$TestAlias -or $Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') { throw 'Read requires lab tenant and test alias.' }
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2
Connect-MgGraph -TenantId $Tenant -Scopes @('LicenseAssignment.Read.All','User.Read.All') -ContextScope Process -NoWelcome
$ctx=Get-MgContext
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") { throw 'Wrong account/tenant.' }
$base='https://graph.microsoft.com/v1.0'
$upn="$TestAlias@$Tenant"
$u=Invoke-MgGraphRequest -Method GET -Uri ('{0}/users/{1}?$select=id,userPrincipalName,accountEnabled' -f $base,[uri]::EscapeDataString($upn))
if ($u.userPrincipalName -ne $upn) { throw 'Unexpected user.' }
function Read-List([string]$Uri) {
 do {$r=Invoke-MgGraphRequest -Method GET -Uri $Uri; foreach($x in @($r.value)){if($x){$x}}; $Uri=$r.'@odata.nextLink'} while($Uri)
}
Write-Host 'Subscribed SKU inventory (license names require verification in portal)' -ForegroundColor Cyan
Read-List "$base/subscribedSkus" | ForEach-Object {[pscustomobject]@{Sku=$_.skuPartNumber; Enabled=$_.prepaidUnits.enabled; Consumed=$_.consumedUnits}}
Write-Host "License details for authorized test: $upn" -ForegroundColor Cyan
Write-Host "Account enabled: $($u.accountEnabled)"
$details=@(Read-List "$base/users/$($u.id)/licenseDetails")
foreach($sku in $details){
 [pscustomobject]@{Sku=$sku.skuPartNumber; SkuId=$sku.skuId; CopilotNamedPlans=(@($sku.servicePlans | Where-Object {$_.servicePlanName -match 'COPILOT'} | ForEach-Object {"$($_.servicePlanName):$($_.provisioningStatus)"}) -join '; ')}
}
Write-Host 'SKU/plan-name evidence alone does not establish Copilot entitlement or effective site permissions. Confirm in admin readiness report and test as the intended identity.' -ForegroundColor Yellow
