#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$TestAlias
)
$ErrorActionPreference = 'Stop'
if ($Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') { throw 'Specify the authorized lab tenant.' }
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2 -ErrorAction Stop
Connect-MgGraph -TenantId $Tenant -Scopes @('Policy.Read.AuthenticationMethod','AuditLog.Read.All','User.Read.All') -ContextScope Process -NoWelcome -ErrorAction Stop
$ctx = Get-MgContext
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") { throw 'Wrong account or tenant. Use the lab administrator.' }
$base = 'https://graph.microsoft.com/v1.0'
$upn = "$TestAlias@$Tenant"
if ($ctx.Account -eq $upn) { throw 'Read the test user from the authorized administrator session.' }
$u = Invoke-MgGraphRequest -Method GET -Uri ('{0}/users/{1}?$select=id,displayName,userPrincipalName,accountEnabled,userType' -f $base,[uri]::EscapeDataString($upn))
if ($u.userPrincipalName -ne $upn -or $u.userType -ne 'Member') { throw 'Unexpected user; choose a lab member.' }
$p = Invoke-MgGraphRequest -Method GET -Uri "$base/policies/authenticationMethodsPolicy"
$methods = @()
$uri = "$base/policies/authenticationMethodsPolicy/authenticationMethodConfigurations"
do {
    $page = Invoke-MgGraphRequest -Method GET -Uri $uri
    $methods += @($page.value)
    $uri = $page.'@odata.nextLink'
} while ($uri)
Write-Host 'AUTHENTICATION METHOD POLICY (configuration, not effective access)' -ForegroundColor Cyan
[pscustomobject]@{ PolicyName=$p.displayName; MigrationState=$p.policyMigrationState } | Format-List
foreach ($m in $methods) {
    if ($m) {
        [pscustomobject]@{ Method = $m.id; State = $m.state; IncludeTargets = (@($m.includeTargets | ForEach-Object { $_.id }) -join ', '); ExcludeTargets = (@($m.excludeTargets | ForEach-Object { $_.id }) -join ', ') }
    }
}
Write-Host 'REGISTRATION REPORT (may be delayed; no record is not a negative result)' -ForegroundColor Cyan
try {
    $r = Invoke-MgGraphRequest -Method GET -Uri "$base/reports/authenticationMethods/userRegistrationDetails/$($u.id)"
    [pscustomobject]@{
        User = $u.userPrincipalName
        EnabledAccount = $u.accountEnabled
        MfaRegistered = $r.isMfaRegistered
        MfaCapable = $r.isMfaCapable
        SsprEnabled = $r.isSsprEnabled
        SsprRegistered = $r.isSsprRegistered
        SsprCapable = $r.isSsprCapable
        Methods = (@($r.methodsRegistered) -join ', ')
        LastUpdated = $r.lastUpdatedDateTime
    } | Format-List
} catch { Write-Warning "Report unavailable or not yet populated. Verify in Entra portal; no registration conclusion: $($_.Exception.Message)" }
Write-Host 'Read-only. Verify SSPR group, effective method targeting and password protection in portal.' -ForegroundColor Green
