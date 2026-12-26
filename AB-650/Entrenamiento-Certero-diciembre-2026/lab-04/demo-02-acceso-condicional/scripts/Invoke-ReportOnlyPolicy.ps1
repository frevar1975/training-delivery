#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$TestAlias,
    [ValidateSet('Inspect','Create','Verify','Logs','Reset')][string]$Mode = 'Inspect',
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
if ($Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') { throw 'Specify a real authorized lab tenant.' }
$write = $Mode -in @('Create','Reset')
if ($write -and !$Apply) { throw 'Write requires -Apply.' }
Import-Module Microsoft.Graph.Authentication -RequiredVersion 2.41.2 -ErrorAction Stop
$scopes = @('User.Read.All','Policy.Read.All','RoleManagement.Read.Directory')
if ($write) { $scopes += 'Policy.ReadWrite.ConditionalAccess' }
if ($Mode -eq 'Logs') { $scopes += 'AuditLog.Read.All' }
Connect-MgGraph -TenantId $Tenant -Scopes $scopes -ContextScope Process -NoWelcome -ErrorAction Stop
$ctx = Get-MgContext
$upn = "$TestAlias@$Tenant"
if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant" -or $ctx.Account -eq $upn) { throw 'Use authorized instructor account, never the test user.' }
$base = 'https://graph.microsoft.com/v1.0'
$user = Invoke-MgGraphRequest -Method GET -Uri ('{0}/users/{1}?$select=id,userPrincipalName,userType,accountEnabled' -f $base,[uri]::EscapeDataString($upn))
if ($user.userPrincipalName -ne $upn -or $user.userType -ne 'Member') { throw 'Select a dedicated internal test account.' }
if ($Mode -eq 'Create' -and !$user.accountEnabled) { throw 'Test user must already be enabled by its owner.' }
function Read-List([string]$Uri,[hashtable]$Headers=@{}) {
    do {
        $r = Invoke-MgGraphRequest -Method GET -Uri $Uri -Headers $Headers
        foreach ($item in @($r.value)) { if ($item) { $item } }
        $Uri = $r.'@odata.nextLink'
    } while ($Uri)
}
# Active directory roles (including indirect membership). PIM eligibility and emergency designation are checked manually.
$roleUri = ('{0}/users/{1}/transitiveMemberOf/microsoft.graph.directoryRole?$count=true&$select=id,displayName' -f $base,$user.id)
if ($Mode -eq 'Create') {
    $roles = @(Read-List $roleUri @{ConsistencyLevel="eventual"})
    if ($roles.Count) { throw 'The test identity has an active directory role; do not target it.' }
}
$name = "AB650-L4-ReportOnly-MFA-$TestAlias"
$filter = [uri]::EscapeDataString("displayName eq '$name'")
$listUri = ('{0}/identity/conditionalAccess/policies?$filter={1}' -f $base,$filter)
$statePath = Join-Path $PSScriptRoot ("$($ctx.TenantId)-$TestAlias.state.json")
$existing = @(Read-List $listUri)
if ($existing.Count -gt 1) { throw 'Duplicate policy display name. Stop; inspect manually.' }
function Verify-Policy($p) {
    if ($p.displayName -ne $name -or $p.state -ne 'enabledForReportingButNotEnforced' -or
        @($p.conditions.users.includeUsers).Count -ne 1 -or $p.conditions.users.includeUsers[0] -ne $user.id -or
        @($p.conditions.users.includeGroups).Count -ne 0 -or @($p.conditions.users.includeRoles).Count -ne 0 -or
        @($p.conditions.applications.includeApplications).Count -ne 1 -or $p.conditions.applications.includeApplications[0] -ne 'All' -or
        @($p.grantControls.builtInControls).Count -ne 1 -or $p.grantControls.builtInControls[0] -ne 'mfa') {
        throw 'Policy does not match the exact report-only lab template. Never modify or delete it automatically.'
    }
    [pscustomobject]@{ Name = $p.displayName; Id = $p.id; State = $p.state; Target = $upn; Grant = 'MFA' }
}
switch ($Mode) {
    'Inspect' {
        [pscustomobject]@{ TestUser = $upn; AccountEnabled = $user.accountEnabled; PolicyName = $name; Existing = $existing.Count }
        if ($existing.Count) { Verify-Policy $existing[0] }
    }
    'Create' {
        if ($existing.Count -or (Test-Path -LiteralPath $statePath)) { throw 'Existing policy or local state. Verify/reset before repeating.' }
        Write-Host "This creates ONE Report-only policy for $upn. No active policy is edited."
        Write-Host 'Manually confirm user has no PIM eligibility, emergency access designation or administrator responsibility.'
        if ((Read-Host 'Type REPORTONLY to confirm the dedicated test identity') -cne 'REPORTONLY') { throw 'Cancelled.' }
        $body = @{
            displayName = $name
            state = 'enabledForReportingButNotEnforced'
            conditions = @{
                users = @{ includeUsers = @($user.id); excludeUsers = @(); includeGroups = @(); includeRoles = @() }
                applications = @{ includeApplications = @('All') }
                clientAppTypes = @('all')
            }
            grantControls = @{ operator = 'OR'; builtInControls = @('mfa') }
        }
        $p = Invoke-MgGraphRequest -Method POST -Uri "$base/identity/conditionalAccess/policies" -Body ($body | ConvertTo-Json -Depth 10) -ContentType 'application/json'
        if (!$p.id) { throw 'Creation response has no ID. Inspect portal manually; do not repeat blindly.' }
        # Store the unique object ID immediately; no secrets.
        [pscustomobject]@{ tenantId=$ctx.TenantId; id=$p.id; userId=$user.id; name=$name } | ConvertTo-Json | Set-Content -LiteralPath $statePath -Encoding UTF8
        $p = Invoke-MgGraphRequest -Method GET -Uri "$base/identity/conditionalAccess/policies/$($p.id)"
        Verify-Policy $p
        Write-Host "State recorded: $statePath" -ForegroundColor Green
    }
    'Verify' {
        if ($existing.Count -ne 1) { throw 'Policy not found.' }
        Verify-Policy $existing[0]
    }
    'Logs' {
        if ($existing.Count -ne 1) { throw 'Policy not found.' }
        $p = $existing[0]
        Verify-Policy $p
        $since = [datetime]::UtcNow.AddDays(-1).ToString('yyyy-MM-ddTHH:mm:ssZ')
        $f = [uri]::EscapeDataString("userId eq '$($user.id)' and createdDateTime ge $since")
        $uri = ('{0}/auditLogs/signIns?$filter={1}&$top=25' -f $base,$f)
        $response = Invoke-MgGraphRequest -Method GET -Uri $uri -Headers @{Prefer="include-unknown-enum-members"}
        $matches = @(
            foreach ($event in @($response.value)) {
                foreach ($evaluated in @($event.appliedConditionalAccessPolicies)) {
                    if ($evaluated.id -eq $p.id) {
                        [pscustomobject]@{ Created=$event.createdDateTime; Application=$event.appDisplayName; Result=$evaluated.result; SignInId=$event.id }
                    }
                }
            }
        )
        if (!$matches.Count) { Write-Warning 'No matching evidence in latest page: sign in as test user, wait for ingestion, check permissions and portal.' }
        else { $matches | Format-Table -AutoSize }
    }
    'Reset' {
        if (!(Test-Path -LiteralPath $statePath)) { throw 'No local ownership record. Do not delete by display name; use your recorded portal ID.' }
        $s = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
        if ($s.tenantId -ne $ctx.TenantId -or $s.userId -ne $user.id -or $s.name -ne $name -or $existing.Count -ne 1 -or $s.id -ne $existing[0].id) { throw 'State or policy mismatch. Manual review required.' }
        Verify-Policy $existing[0]
        if ((Read-Host "Type DELETE to remove only $($s.id)") -cne 'DELETE') { throw 'Cancelled.' }
        $null = Invoke-MgGraphRequest -Method DELETE -Uri "$base/identity/conditionalAccess/policies/$($s.id)"
        $remaining = @(Read-List $listUri)
        if ($remaining.Count) { throw 'Policy still listed. Preserve state and verify later.' }
        Remove-Item -LiteralPath $statePath
        Write-Host 'Report-only policy removed; existing enforced policies untouched.' -ForegroundColor Green
    }
}
