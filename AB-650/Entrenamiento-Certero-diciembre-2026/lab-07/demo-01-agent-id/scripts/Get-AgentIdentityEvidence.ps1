#Requires -Version 5.1
[CmdletBinding()]
param(
 [ValidateSet('Read','Simulate')][string]$Mode='Simulate',
 [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
 [guid]$ObjectId
)
$ErrorActionPreference='Stop'
if ($Mode -eq 'Simulate') {
 $data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
 $c=Get-Content -LiteralPath (Join-Path $data 'agents-case.json') -Raw | ConvertFrom-Json
 if ($c.source -notlike 'SYNTHETIC*') { throw 'Expected synthetic fixture.' }
 Write-Host $c.source -ForegroundColor Yellow
 $c.identity | Format-List
 Write-Host 'If sponsor changes role, transfer to an accountable approved successor; no real workflow run.'
 return
}
if (!$Tenant -or $Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.' -or !$ObjectId -or $ObjectId -eq [guid]::Empty) { throw 'Read requires the authorized lab tenant and exact Agent identity Object ID (not registry ID).' }
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2
Connect-MgGraph -TenantId $Tenant -Scopes 'AgentIdentity.Read.All' -ContextScope Process -NoWelcome
$ctx=Get-MgContext
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") { throw 'Wrong account/tenant.' }
$uri='https://graph.microsoft.com/v1.0/servicePrincipals/{0}/microsoft.graph.agentIdentity' -f $ObjectId
$a=Invoke-MgGraphRequest -Method GET -Uri $uri
if ($a.id -ne $ObjectId.ToString()) { throw 'Unexpected object returned.' }
[pscustomobject]@{ObjectId=$a.id; DisplayName=$a.displayName; ServicePrincipalType=$a.servicePrincipalType; BlueprintId=$a.agentIdentityBlueprintId; AccountEnabled=$a.accountEnabled} | Format-List
Write-Host 'Read-only: confirm ownership, sponsor, manager, entitlement grant and CA scope in Entra. Blank properties are not proof of absence.'
