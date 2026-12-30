#Requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Practice','Tenant')][string]$Mode = 'Practice',
    [guid]$TenantId,
    [string]$ExpectedAccount,
    [guid]$AdministrativeUnitId
)
$ErrorActionPreference = 'Stop'
function Get-MembershipResult {
    param([object[]]$Devices,[string[]]$ActualMemberIds = @(),[switch]$CompareActual)
    foreach ($d in $Devices) {
        $trustOK = $d.trustType -eq 'Workplace'
        $osOK = $d.operatingSystem -in @('Windows','Android')
        [pscustomobject]@{
            Device = $d.displayName
            TrustType = $d.trustType
            OS = $d.operatingSystem
            TrustOK = $trustOK
            OSOK = $osOK
            Expected = if ($trustOK -and $osOK) {'SI'} else {'NO'}
            Actual = if ($CompareActual) {if ($d.id -in $ActualMemberIds) {'SI'} else {'NO'}} else {'N/A'}
        }
    }
}
function Get-GraphCollection {
    param([string]$Uri)
    do {
        $response = Invoke-MgGraphRequest -Method GET -Uri $Uri -OutputType PSObject
        foreach ($item in @($response.value)) { if ($null -ne $item) { $item } }
        $Uri = $response.'@odata.nextLink'
        if ($Uri -and $Uri -notlike 'https://graph.microsoft.com/*') { throw 'URL de paginacion inesperada.' }
    } while ($Uri)
}
if ($Mode -eq 'Practice') {
    $devices = @(
        [pscustomobject]@{displayName='PC-LAB-A'; trustType='AzureAD'; operatingSystem='Windows'}
        [pscustomobject]@{displayName='PC-LAB-B'; trustType='Workplace'; operatingSystem='Windows'}
        [pscustomobject]@{displayName='MOBILE-LAB-A'; trustType='Workplace'; operatingSystem='iOS'}
        [pscustomobject]@{displayName='MOBILE-LAB-B'; trustType='Workplace'; operatingSystem='Android'}
        [pscustomobject]@{displayName='PC-LAB-C'; trustType='ServerAD'; operatingSystem='Windows'}
        [pscustomobject]@{displayName='MOBILE-LAB-C'; trustType='Workplace'; operatingSystem='AndroidEnterprise'}
    )
    $results = @(Get-MembershipResult -Devices $devices)
    if (@($results | Where-Object Expected -eq 'SI').Count -ne 2) { throw 'Fallo de la prueba local.' }
    Write-Host 'SIMULACION LOCAL - sin conexion ni cambios en el tenant.' -ForegroundColor Cyan
    $results | Format-Table -AutoSize
    Write-Host '[OK] 2 de 6 coinciden con la regla de practica.' -ForegroundColor Green
    return
}
if (-not $TenantId -or $TenantId -eq [guid]::Empty -or $ExpectedAccount -notmatch '^[^@\s]+@[^@\s]+$') {
    throw 'Modo Tenant exige -TenantId (GUID verificado) y -ExpectedAccount (UPN autorizado exacto).'
}
if (-not (Get-Module -ListAvailable Microsoft.Graph.Authentication)) {
    throw 'Falta Microsoft.Graph.Authentication. Instala el modulo solo con permiso: Install-Module Microsoft.Graph.Authentication -Scope CurrentUser -Repository PSGallery'
}
Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
if (Get-MgContext) { throw 'Ya existe una sesion Graph. Abre PowerShell limpio o desconecta y vuelve a ejecutar.' }
$scopes = @('Device.Read.All')
if ($AdministrativeUnitId -and $AdministrativeUnitId -ne [guid]::Empty) { $scopes += 'AdministrativeUnit.Read.All' }
Write-Host "Solo lectura. Tenant: $TenantId | Cuenta: $ExpectedAccount | Scopes: $($scopes -join ', ')"
Connect-MgGraph -TenantId $TenantId -Scopes $scopes -ContextScope Process -NoWelcome
try {
    $ctx = Get-MgContext
    if (-not $ctx -or $ctx.TenantId -ne $TenantId.ToString() -or $ctx.Account -ne $ExpectedAccount) {
        throw 'La identidad o el tenant no coinciden. No se consultaron dispositivos.'
    }
    foreach ($scope in $scopes) { if ($scope -notin $ctx.Scopes) { throw "Permiso faltante: $scope" } }
    $compare = $false
    $members = @()
    if ($AdministrativeUnitId -and $AdministrativeUnitId -ne [guid]::Empty) {
        $auUrl = 'https://graph.microsoft.com/v1.0/directory/administrativeUnits/' + $AdministrativeUnitId
        $au = Invoke-MgGraphRequest -Method GET -Uri ($auUrl + '?$select=id,displayName,membershipType,membershipRule,membershipRuleProcessingState') -OutputType PSObject
        Write-Host "AU real: $($au.displayName) | Tipo: $($au.membershipType) | Estado: $($au.membershipRuleProcessingState)"
        Write-Host "Regla real: $($au.membershipRule)"
        Write-Host 'La columna Expected evalua la regla del ejercicio, no una regla distinta de tu AU.'
        $members = @(Get-GraphCollection -Uri ($auUrl + '/members?$select=id') | ForEach-Object { $_.id })
        $compare = $true
    }
    $devices = @(Get-GraphCollection -Uri 'https://graph.microsoft.com/v1.0/devices?$select=id,displayName,trustType,operatingSystem')
    if ($devices.Count -eq 0) { Write-Warning 'No hay objetos de dispositivo visibles en ese directorio.'; return }
    $results = @(Get-MembershipResult -Devices $devices -ActualMemberIds $members -CompareActual:$compare)
    $results | Format-Table -AutoSize
    Write-Host "Objetos evaluados: $($devices.Count) | Esperados: $(@($results | Where-Object Expected -eq 'SI').Count)"
    if ($compare) { Write-Host 'Actual = membresia observada en el momento de la consulta. La coincidencia depende de la regla real y el tiempo de procesamiento.' }
} finally {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}
