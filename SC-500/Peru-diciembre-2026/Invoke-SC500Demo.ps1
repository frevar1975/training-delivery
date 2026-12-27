#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^\d{2}$')][string]$Demo,
    [ValidatePattern('^[A-Za-z][A-Za-z0-9-]*$')][string]$Action = 'Inspect',
    [Parameter(Mandatory)][guid]$TenantId,
    [Parameter(Mandatory)][guid]$SubscriptionId,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
    [ValidatePattern('^[a-z0-9]+$')][string]$Location = 'eastus2',
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [ValidatePattern('^[A-Za-z0-9._-]+\.onmicrosoft\.com$')][string]$TenantDomain,
    [string]$ResourceId,
    [switch]$Apply
)
$ErrorActionPreference='Stop'
$TenantId = $TenantId.ToString()
$SubscriptionId = $SubscriptionId.ToString()
$manifest = Get-Content (Join-Path $PSScriptRoot 'scripts/catalog.json') -Raw | ConvertFrom-Json
$lab = @($manifest | Where-Object id -eq $Demo)
if ($lab.Count -ne 1) { throw "Demo desconocido: $Demo" }
if ($lab[0].environment -ne 'azure') { throw "Demo $Demo pertenece al NUEVO tenant MCT. Usa Invoke-SC500MCT.ps1 con TenantId y ExpectedAccount, sin Azure CLI ni SubscriptionId." }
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
