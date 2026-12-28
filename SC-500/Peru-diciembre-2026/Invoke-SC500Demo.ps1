#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^\d{2}$')][string]$Demo,
    [ValidatePattern('^[A-Za-z][A-Za-z0-9-]*$')][string]$Action = 'Inspect',
    [guid]$TenantId,
    [guid]$SubscriptionId,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
    [ValidatePattern('^[a-z0-9]+$')][string]$Location = 'eastus2',
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [ValidatePattern('^[A-Za-z0-9._-]+\.onmicrosoft\.com$')][string]$TenantDomain,
    [string]$ResourceId,
    [switch]$Apply
)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$profileFile = Join-Path (Join-Path $base 'SC500-Peru') 'profiles.json'
if (Test-Path -LiteralPath $profileFile) {
    $sc500Profile = & (Join-Path $PSScriptRoot 'Get-SC500LocalProfile.ps1') -Profile azure
    if (($TenantId -ne [guid]::Empty -and $TenantId -ne [guid]$sc500Profile.tenantId) -or
        ($SubscriptionId -ne [guid]::Empty -and $SubscriptionId -ne [guid]$sc500Profile.subscriptionId)) {
        throw 'Los IDs indicados no corresponden al TENANT AZURE guardado. Actualiza el perfil de forma explícita.'
    }
    $TenantId = [guid]$sc500Profile.tenantId
    $SubscriptionId = [guid]$sc500Profile.subscriptionId
    if (-not $PSBoundParameters.ContainsKey('TestUser') -and $sc500Profile.testUser) { $TestUser = $sc500Profile.testUser }
    if (-not $PSBoundParameters.ContainsKey('Location') -and $sc500Profile.location) { $Location = $sc500Profile.location }
    if (-not $PSBoundParameters.ContainsKey('TenantDomain') -and $sc500Profile.domain) { $TenantDomain = $sc500Profile.domain }
    $requiredAccount = if ($Demo -eq '01' -and $Action -in @('TestReader','Validate')) { $TestUser } else { $sc500Profile.admin }
    if ($ExpectedAccount -and $requiredAccount -and $ExpectedAccount -ne $requiredAccount) { throw 'Cuenta esperada no coincide con el perfil Azure de este paso.' }
    if (-not $ExpectedAccount -and $requiredAccount) { $ExpectedAccount = $requiredAccount }
}
if ($TenantId -eq [guid]::Empty -or $SubscriptionId -eq [guid]::Empty) { throw 'Configura TENANT AZURE o proporciona ambos IDs explícitamente.' }
$TenantId = $TenantId.ToString()
$SubscriptionId = $SubscriptionId.ToString()
$manifest = Get-Content (Join-Path $PSScriptRoot 'scripts/catalog.json') -Raw | ConvertFrom-Json
$lab = @($manifest | Where-Object id -eq $Demo)
if ($lab.Count -ne 1) { throw "Demo desconocido: $Demo" }
if ($lab[0].environment -ne 'azure') { throw "Demo $Demo pertenece al NUEVO tenant MCT. Usa Invoke-SC500MCT.ps1 con TenantId y ExpectedAccount, sin Azure CLI ni SubscriptionId." }
if ($Demo -eq '01' -and $Action -in @('Prepare','TestReader','Remediate','Validate') -and -not $TestUser) {
    throw 'Guarda un usuario de prueba de TENANT AZURE antes de ejecutar este paso.'
}
$step = @($lab.actions | Where-Object name -eq $Action)
if ($step.Count -ne 1) { throw "Acción no disponible. Acciones: $($lab.actions.name -join ', ')" }
$path = Join-Path $PSScriptRoot $lab.script
if (-not (Test-Path -LiteralPath $path)) { throw "No existe $path. Ejecuta git pull." }
$bytes = [Text.Encoding]::UTF8.GetBytes("$TenantId/$SubscriptionId/$Demo")
$Suffix = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).Substring(0,8).ToLowerInvariant()
$Rg = "rg-sc500-pe-$Demo-$Suffix"
$Scope = "/subscriptions/$SubscriptionId/resourceGroups/$Rg"
. (Join-Path $PSScriptRoot 'scripts/SC500.Common.ps1')
Write-Host "=== SC-500 | AZURE ACTUAL | DEMO $Demo | $($lab.title) | $Action ===" -ForegroundColor Cyan
Assert-Context
Write-Info "Grupo previsto: $Rg | Región: $Location"
if ($step.write) { Confirm-LabChange }
try {
    & $path
    Write-Info "Paso terminado sin error de ejecución. Comprueba el resultado esperado en el índice; no implica validación de todos los controles."
} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    throw
}
