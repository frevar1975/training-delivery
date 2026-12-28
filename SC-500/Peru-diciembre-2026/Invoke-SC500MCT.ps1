#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('03','04','13','14','20','22')][string]$Demo,
    [ValidateSet('Inspect','Validate')][string]$Action='Inspect',
    [guid]$TenantId,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [switch]$UseDeviceCode
)
$ErrorActionPreference='Stop'
if ($TenantId -eq [guid]::Empty -or -not $ExpectedAccount) {
    $sc500Profile = & (Join-Path $PSScriptRoot 'Get-SC500LocalProfile.ps1') -Profile copilot
    if (($TenantId -ne [guid]::Empty -and $TenantId -ne [guid]$sc500Profile.tenantId) -or ($ExpectedAccount -and $ExpectedAccount -ne $sc500Profile.admin)) { throw 'Los parámetros no corresponden al TENANT COPILOT MCT guardado.' }
    $TenantId = [guid]$sc500Profile.tenantId
    $ExpectedAccount = $sc500Profile.admin
    if (-not $TestUser -and $sc500Profile.testUser -and $Demo -in @('03','13','14','22')) { $TestUser = $sc500Profile.testUser }
}
. (Join-Path $PSScriptRoot 'scripts/SC500.MCT.ps1')
if ($Action -eq 'Validate' -and $Demo -ne '03') { throw 'Validate mediante Graph solo está disponible para demo 03; sigue la ruta gráfica del resto.' }
if (($Demo -eq '03' -and $Action -eq 'Validate') -or $Demo -eq '14') {
    if (-not $TestUser -or $TestUser -eq $ExpectedAccount) { throw 'Indica un UPN de prueba distinto de la cuenta administrativa. No uses cuentas de emergencia.' }
}
$scopes = switch ($Demo) {
    '03' { if ($Action -eq 'Validate') { 'AuditLog.Read.All';'Policy.Read.All' } else { 'Policy.Read.All' } }
    '04' { 'Application.Read.All' }
    '13' { 'LicenseAssignment.Read.All' }
    '14' { 'User.ReadBasic.All';'RoleManagement.Read.Directory';'RoleEligibilitySchedule.Read.Directory' }
    '20' { 'Application.Read.All' }
    '22' { 'LicenseAssignment.Read.All' }
}
Write-Host "=== SC-500 | NUEVO TENANT MCT | DEMO $Demo | $Action | SOLO LECTURA ===" -ForegroundColor Cyan
Connect-SC500Mct -TenantId $TenantId -ExpectedAccount $ExpectedAccount -Scopes $scopes -UseDeviceCode:$UseDeviceCode
try {
    switch ($Demo) {
        '03' {
            if ($Action -eq 'Inspect') {
                Get-SC500GraphCollection -Uri 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' |
                    Select-Object displayName,state,id | Format-Table -AutoSize
            } else {
                $upn = $TestUser.Replace("'","''")
                $since = (Get-Date).ToUniversalTime().AddHours(-24).ToString('yyyy-MM-ddTHH:mm:ssZ')
                $filter = [uri]::EscapeDataString("userPrincipalName eq '$upn' and createdDateTime ge $since")
                $events=@(Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/auditLogs/signIns?`$filter=$filter&`$top=25" -MaxPages 4)
                if (-not $events.Count) { Write-Warning 'No hay eventos en el período consultado; confirma sign-in del usuario test, licencia y propagación. No prueba que la política no aplique.' }
                foreach($event in $events) {
                    [pscustomobject]@{
                        Fecha=$event.createdDateTime
                        Aplicacion=$event.appDisplayName
                        EstadoCA=$event.conditionalAccessStatus
                        Politicas=(@($event.appliedConditionalAccessPolicies | ForEach-Object {"$($_.displayName): $($_.result)"}) -join '; ')
                    }
                }
                if ($events.Count) { Write-Host 'Si Politicas está vacío, verifica el rol de lectura de CA y el permiso Policy.Read.All; no asumas ausencia de políticas.' -ForegroundColor Cyan }
            }
        }
        '04' {
            $filter=[uri]::EscapeDataString("displayName eq 'sc500-demo04-jwt'")
            $apps=@(Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/applications?`$filter=$filter&`$select=displayName,appId,signInAudience,isFallbackPublicClient")
            if (-not $apps.Count) { Write-Host '[INFO] No se encontró registro con el nombre exacto sc500-demo04-jwt.' }
            $apps | Format-Table displayName,appId,signInAudience,isFallbackPublicClient -AutoSize
        }
        '13' { Show-SC500MctLicenses -ExpectedAccount $ExpectedAccount -TestUser $TestUser }
        '14' {
            $uid=[uri]::EscapeDataString($TestUser)
            $u=Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/${uid}?`$select=id,displayName,userPrincipalName" -OutputType PSObject -ErrorAction Stop
            if ($u.userPrincipalName -ne $TestUser -or $u.userPrincipalName -eq $ExpectedAccount) { throw 'Cuenta prueba no coincide.' }
            $u | Select-Object displayName,userPrincipalName,id | Format-Table -AutoSize
            $filter=[uri]::EscapeDataString("principalId eq '$($u.id)'")
            Write-Host '=== Asignaciones activas directas ===' -ForegroundColor Cyan
            Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments?`$filter=$filter" | Select-Object roleDefinitionId,directoryScopeId,principalId | Format-Table -AutoSize
            Write-Host '=== Instancias elegibles directas ===' -ForegroundColor Cyan
            Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleEligibilityScheduleInstances?`$filter=$filter" | Select-Object roleDefinitionId,directoryScopeId,startDateTime,endDateTime | Format-Table -AutoSize
            Write-Warning 'La consulta directa no descarta roles heredados vía grupos ni cuentas de emergencia. Valida en el portal antes de cualquier activación.'
        }
        '20' {
            $filter=[uri]::EscapeDataString("startsWith(displayName,'SC500')")
            $sp=@(Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/servicePrincipals?`$filter=$filter&`$select=id,displayName,appId,servicePrincipalType")
            $sp | Select-Object displayName,appId,servicePrincipalType,@{N='TipoGraph';E={$_.'@odata.type'}} | Format-Table -AutoSize
            if (-not $sp.Count) { Write-Warning 'No se encontraron principales con prefijo SC500. El inventario de Agent ID real se comprueba en Entra.' }
            Write-Warning 'Esta lista no prueba licencia Agent 365 ni posibilidad de CA para agentes. Verifica el tipo real y la licencia en portal; no crees políticas sin alcance explícito.'
        }
        '22' {
            Show-SC500MctLicenses -ExpectedAccount $ExpectedAccount -TestUser $TestUser
            Write-Host 'Abre https://securitycopilot.microsoft.com y comprueba el workspace, la capacidad incluida y el consumo. E5 no garantiza Security Copilot habilitado en una licencia temporal MCT.' -ForegroundColor Cyan
        }
    }
    Write-Host '[OK] Consulta finalizada. La evidencia de controles y disponibilidad debe revisarse en portal.' -ForegroundColor Green
} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Detente. Confirma cuenta, rol, consentimiento de lectura y licencias. No cambies CA ni eleves permisos sin autorización.' -ForegroundColor Yellow
    throw
}
