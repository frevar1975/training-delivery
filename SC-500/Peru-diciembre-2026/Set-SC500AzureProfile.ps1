# Compatible con PowerShell 5.1 y 7; solo guarda el contexto CLI actual localmente.
[CmdletBinding()]
param(
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [ValidatePattern('^[a-z0-9]+$')][string]$Location='eastus2',
    [ValidatePattern('^[a-zA-Z0-9.-]+\.onmicrosoft\.com$')][string]$TenantDomain,
    [guid]$SubscriptionId = [guid]::Empty,
    [switch]$ClearTestUser
)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$dir = Join-Path $base 'SC500-Peru'
$file = Join-Path $dir 'profiles.json'
if (-not (Test-Path -LiteralPath $file)) { throw 'Inicializa primero TENANT COPILOT MCT y TENANT ANTIGUO (AB-650).' }
$data = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
if ($data.schemaVersion -ne 1) { throw 'Versión de perfiles incorrecta.' }
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Falta Azure CLI.' }
$raw = az account show --output json
if ($LASTEXITCODE -ne 0) { throw 'Inicia sesión y selecciona primero la suscripción Azure autorizada.' }
$account = $raw | ConvertFrom-Json
$tid = [guid]$account.tenantId
$sid = [guid]$account.id
if ($account.state -ne 'Enabled' -or $tid -eq [guid]::Empty -or $sid -eq [guid]::Empty) { throw 'Contexto Azure no válido.' }
if ($SubscriptionId -ne [guid]::Empty -and $sid -ne $SubscriptionId) {
    throw 'La suscripción activa no es la solicitada. Ejecuta az account set y vuelve a intentar.'
}
if ($ClearTestUser -and $TestUser) { throw 'Selecciona -ClearTestUser o -TestUser, no ambos.' }
# No reasignar vacíos a parámetros con ValidatePattern (PowerShell valida también las asignaciones).
$resolvedTestUser = [string]$TestUser
$resolvedDomain = [string]$TenantDomain
foreach ($key in @('copilot','antiguo')) {
    $identity = $data.tenants.$key
    if (-not $identity -or -not $identity.tenantId) { throw 'Configura los dos perfiles de Microsoft 365 primero.' }
    if ([guid]$identity.tenantId -eq $tid) { throw 'TENANT AZURE debe ser un tercer directorio, distinto de Copilot MCT y AB-650. No se guardó nada.' }
    if ($TenantDomain -and $identity.domain -eq $TenantDomain) { throw 'El dominio Azure coincide con otro perfil. No se guardó nada.' }
}
if ($TenantDomain) {
    # Comprueba la asociación dominio/GUID sin solicitar credenciales ni cambiar Azure.
    $metadata = Invoke-RestMethod -Method Get -Uri "https://login.microsoftonline.com/$TenantDomain/v2.0/.well-known/openid-configuration" -TimeoutSec 20
    if ($metadata.issuer -notmatch '^https://login\.microsoftonline\.com/([0-9a-fA-F-]{36})/v2\.0/?$') { throw 'Emisor OIDC no reconocido. No se guardó nada.' }
    if ([guid]$Matches[1] -ne $tid) { throw 'El dominio indicado no corresponde al Tenant ID de la suscripción activa. No se guardó nada.' }
} elseif ($data.azure -and $data.azure.tenantId -eq $tid.ToString() -and $data.azure.subscriptionId -eq $sid.ToString()) {
    $resolvedDomain = [string]$data.azure.domain
}
$admin = if ($account.user.name -match '^[^\s@]+@[^\s@]+$') { $account.user.name } else { '' }
if (-not $ClearTestUser -and -not $TestUser -and $data.azure -and $data.azure.tenantId -eq $tid.ToString() -and $data.azure.subscriptionId -eq $sid.ToString()) { $resolvedTestUser = [string]$data.azure.testUser }
if ($ClearTestUser) { $resolvedTestUser = '' }
if ($resolvedTestUser -and $resolvedTestUser -notmatch '^[^\s@]+@[^\s@]+
foreach ($identity in @($data.tenants.copilot,$data.tenants.antiguo)) {
    if ($resolvedDomain -and $identity.domain -eq $resolvedDomain) { throw 'El dominio Azure coincide con otro perfil. Especifica -TenantDomain correcto.' }
    if ($resolvedTestUser -and $identity.domain -and $resolvedTestUser.EndsWith('@'+$identity.domain,[StringComparison]::OrdinalIgnoreCase)) { throw 'El usuario test Azure corresponde a otro perfil; usa un usuario del directorio Azure o -ClearTestUser.' }
}
if ($admin -and $resolvedTestUser -and $admin -eq $resolvedTestUser) { throw 'El usuario de prueba debe ser distinto a la cuenta Azure.' }
$data.azure=[ordered]@{tenantId=$tid.ToString();subscriptionId=$sid.ToString();admin=$admin;testUser=$resolvedTestUser;location=$Location;domain=$resolvedDomain}
$temp = Join-Path $dir ('profiles-' + [guid]::NewGuid().ToString() + '.tmp')
try {
    $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $file -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
Write-Host '[OK] TENANT AZURE y su suscripción guardados como perfil predeterminado de los 20 demos Azure. No se alteraron los dos perfiles M365.' -ForegroundColor Green
Write-Host 'Recarga el archivo desde el índice. Verifica la suscripción y cuenta antes de cada demo.'
) { throw 'El usuario de prueba guardado no es un UPN válido. Usa -ClearTestUser o -TestUser.' }
if ($resolvedDomain -and $resolvedDomain -notmatch '^[a-zA-Z0-9.-]+\.onmicrosoft\.com
foreach ($identity in @($data.tenants.copilot,$data.tenants.antiguo)) {
    if ($resolvedDomain -and $identity.domain -eq $resolvedDomain) { throw 'El dominio Azure coincide con otro perfil. Especifica -TenantDomain correcto.' }
    if ($resolvedTestUser -and $identity.domain -and $resolvedTestUser.EndsWith('@'+$identity.domain,[StringComparison]::OrdinalIgnoreCase)) { throw 'El usuario test Azure corresponde a otro perfil; usa un usuario del directorio Azure o -ClearTestUser.' }
}
if ($admin -and $resolvedTestUser -and $admin -eq $resolvedTestUser) { throw 'El usuario de prueba debe ser distinto a la cuenta Azure.' }
$data.azure=[ordered]@{tenantId=$tid.ToString();subscriptionId=$sid.ToString();admin=$admin;testUser=$resolvedTestUser;location=$Location;domain=$resolvedDomain}
$temp = Join-Path $dir ('profiles-' + [guid]::NewGuid().ToString() + '.tmp')
try {
    $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $file -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
Write-Host '[OK] TENANT AZURE y su suscripción guardados como perfil predeterminado de los 20 demos Azure. No se alteraron los dos perfiles M365.' -ForegroundColor Green
Write-Host 'Recarga el archivo desde el índice. Verifica la suscripción y cuenta antes de cada demo.'
) { throw 'Dominio guardado no válido. Especifica -TenantDomain correcto.' }
foreach ($identity in @($data.tenants.copilot,$data.tenants.antiguo)) {
    if ($resolvedDomain -and $identity.domain -eq $resolvedDomain) { throw 'El dominio Azure coincide con otro perfil. Especifica -TenantDomain correcto.' }
    if ($resolvedTestUser -and $identity.domain -and $resolvedTestUser.EndsWith('@'+$identity.domain,[StringComparison]::OrdinalIgnoreCase)) { throw 'El usuario test Azure corresponde a otro perfil; usa un usuario del directorio Azure o -ClearTestUser.' }
}
if ($admin -and $resolvedTestUser -and $admin -eq $resolvedTestUser) { throw 'El usuario de prueba debe ser distinto a la cuenta Azure.' }
$data.azure=[ordered]@{tenantId=$tid.ToString();subscriptionId=$sid.ToString();admin=$admin;testUser=$resolvedTestUser;location=$Location;domain=$resolvedDomain}
$temp = Join-Path $dir ('profiles-' + [guid]::NewGuid().ToString() + '.tmp')
try {
    $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $file -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
Write-Host '[OK] TENANT AZURE y su suscripción guardados como perfil predeterminado de los 20 demos Azure. No se alteraron los dos perfiles M365.' -ForegroundColor Green
Write-Host 'Recarga el archivo desde el índice. Verifica la suscripción y cuenta antes de cada demo.'
