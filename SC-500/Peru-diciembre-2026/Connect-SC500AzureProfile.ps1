# Compatible con PowerShell 5.1 y 7. Solo autentica Azure CLI; no crea recursos.
[CmdletBinding()]
param([switch]$TestUser)
$ErrorActionPreference='Stop'
$p = & (Join-Path $PSScriptRoot 'Get-SC500LocalProfile.ps1') -Profile azure
$expected = if ($TestUser) { $p.testUser } else { $p.admin }
if ($TestUser -and -not $expected) { throw 'Guarda primero el usuario de prueba Azure con Set-SC500AzureProfile.ps1 -TestUser.' }
if ($TestUser) { $env:AZURE_CONFIG_DIR = Join-Path $HOME '.azure-sc500-test' }
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Falta Azure CLI.' }
function Read-ActiveAccount {
    $raw = az account show -o json 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $raw) { return $null }
    $raw | ConvertFrom-Json
}
function Test-Account($a) {
    return ($null -ne $a -and $a.state -eq 'Enabled' -and $a.tenantId -eq $p.tenantId -and $a.id -eq $p.subscriptionId -and (-not $expected -or $a.user.name -eq $expected))
}
$a = Read-ActiveAccount
if (-not (Test-Account $a)) {
    # Si hay otro perfil de Azure, únicamente cambia la sesión de CLI, nunca el directorio de una suscripción.
    if ($expected) { Write-Host "Selecciona la cuenta autorizada: $expected" -ForegroundColor Cyan }
    az login --tenant $p.tenantId
    if ($LASTEXITCODE -ne 0) { throw 'Inicio de sesión Azure cancelado o fallido.' }
    az account set --subscription $p.subscriptionId
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo seleccionar la suscripción Azure guardada.' }
    $a = Read-ActiveAccount
}
if (-not (Test-Account $a)) { throw 'La sesión no coincide con TENANT AZURE, la suscripción o la cuenta guardada.' }
Write-Host "[OK] TENANT AZURE | Cuenta: $($a.user.name) | Suscripción: $($a.name)" -ForegroundColor Green
