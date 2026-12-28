#requires -Version 7.0
[CmdletBinding()]
param(
    [guid]$TenantId,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [switch]$UseDeviceCode,
    [switch]$AllServicePlans
)
$ErrorActionPreference='Stop'
if ($TenantId -eq [guid]::Empty -or -not $ExpectedAccount) {
    $sc500Profile = & (Join-Path $PSScriptRoot 'Get-SC500LocalProfile.ps1') -Profile copilot
    if (($TenantId -ne [guid]::Empty -and $TenantId -ne [guid]$sc500Profile.tenantId) -or ($ExpectedAccount -and $ExpectedAccount -ne $sc500Profile.admin)) { throw 'Parámetros distintos del TENANT COPILOT MCT guardado.' }
    $TenantId = [guid]$sc500Profile.tenantId
    $ExpectedAccount = $sc500Profile.admin
    if (-not $TestUser -and $sc500Profile.testUser) { $TestUser = $sc500Profile.testUser }
}
. (Join-Path $PSScriptRoot 'scripts/SC500.MCT.ps1')
Write-Host '=== SC-500 · Lab 00 · Validar tenant MCT ===' -ForegroundColor Cyan
Connect-SC500Mct -TenantId $TenantId -ExpectedAccount $ExpectedAccount -Scopes 'LicenseAssignment.Read.All' -UseDeviceCode:$UseDeviceCode
Show-SC500MctLicenses -ExpectedAccount $ExpectedAccount -TestUser $TestUser -AllServicePlans:$AllServicePlans
Write-Host 'Siguiente: valida portales y vigencia contractual del beneficio; no cambies planes ni adquieras capacidad.' -ForegroundColor Cyan
