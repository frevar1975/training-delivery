#requires -Version 7.0
[CmdletBinding()]param([guid]$TenantId,[guid]$SubscriptionId,[ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$file = Join-Path (Join-Path $base 'SC500-Peru') 'profiles.json'
if (Test-Path -LiteralPath $file) {
    $sc500Profile = & (Join-Path $PSScriptRoot 'Get-SC500LocalProfile.ps1') -Profile azure
    if (($TenantId -ne [guid]::Empty -and $TenantId -ne [guid]$sc500Profile.tenantId) -or ($SubscriptionId -ne [guid]::Empty -and $SubscriptionId -ne [guid]$sc500Profile.subscriptionId)) { throw 'Los IDs no coinciden con TENANT AZURE guardado.' }
    $TenantId = [guid]$sc500Profile.tenantId
    $SubscriptionId = [guid]$sc500Profile.subscriptionId
    if (-not $ExpectedAccount -and $sc500Profile.admin) { $ExpectedAccount = $sc500Profile.admin }
}
Write-Host 'SC-500 · Perfil AZURE ACTUAL · comprobación local (sin cambios en Azure)'
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Falta Azure CLI: https://learn.microsoft.com/cli/azure/install-azure-cli' }
Write-Host "[OK] PowerShell $($PSVersionTable.PSVersion)"
az version -o json
if ($LASTEXITCODE -ne 0) { throw 'Azure CLI no funciona.' }
$account = az account show -o json
if ($LASTEXITCODE -ne 0) { throw 'Ejecuta az login por separado, termina selección y vuelve a ejecutar.' }
$a = $account | ConvertFrom-Json
if (($TenantId -ne [guid]::Empty -and $a.tenantId -ne $TenantId.ToString()) -or ($SubscriptionId -ne [guid]::Empty -and $a.id -ne $SubscriptionId.ToString())) { throw 'Tenant/suscripción no coinciden.' }
if ($ExpectedAccount -and $a.user.name -ne $ExpectedAccount) { throw 'Cuenta Azure no coincide con el perfil autorizado.' }
$a | Select-Object id,tenantId,name,@{n='Cuenta';e={$_.user.name}} | Format-List
Get-Command python,py -ErrorAction SilentlyContinue | Select-Object Name,Source
Get-Module -ListAvailable Microsoft.Graph.Authentication,PnP.PowerShell | Select-Object Name,Version | Sort-Object Name,Version -Descending
Write-Host '[OK] Contexto Azure verificado. Licencias, permisos, cuota y red se verifican por demo.'
