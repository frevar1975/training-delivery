#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [switch]$UseDeviceCode,
    [switch]$AllServicePlans
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'scripts/SC500.MCT.ps1')
Write-Host '=== SC-500 · Lab 00 · Validar tenant MCT ===' -ForegroundColor Cyan
Connect-SC500Mct -TenantId $TenantId -ExpectedAccount $ExpectedAccount -Scopes 'LicenseAssignment.Read.All' -UseDeviceCode:$UseDeviceCode
Show-SC500MctLicenses -ExpectedAccount $ExpectedAccount -TestUser $TestUser -AllServicePlans:$AllServicePlans
Write-Host 'Siguiente: valida portales y vigencia contractual del beneficio; no cambies planes ni adquieras capacidad.' -ForegroundColor Cyan
