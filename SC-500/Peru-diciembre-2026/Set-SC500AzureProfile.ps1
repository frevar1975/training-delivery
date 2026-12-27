# Compatible con PowerShell 5.1 y 7; solo guarda el contexto CLI actual localmente.
[CmdletBinding()]
param(
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$TestUser,
    [ValidatePattern('^[a-z0-9]+$')][string]$Location='eastus2'
)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$dir = Join-Path $base 'SC500-Peru'
$file = Join-Path $dir 'profiles.json'
if (-not (Test-Path -LiteralPath $file)) { throw 'Inicializa primero TENANT COPILOT y TENANT ANTIGUO.' }
$data = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
if ($data.schemaVersion -ne 1) { throw 'Versión de perfiles incorrecta.' }
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Falta Azure CLI.' }
$raw = az account show --output json
if ($LASTEXITCODE -ne 0) { throw 'Inicia sesión y selecciona primero la suscripción Azure autorizada.' }
$account = $raw | ConvertFrom-Json
$tid = [guid]$account.tenantId
$sid = [guid]$account.id
if ($account.state -ne 'Enabled' -or $tid -eq [guid]::Empty -or $sid -eq [guid]::Empty) { throw 'Contexto Azure no válido.' }
$admin = if ($account.user.name -match '^[^\s@]+@[^\s@]+$') { $account.user.name } else { '' }
if (-not $TestUser -and $data.azure -and $data.azure.tenantId -eq $tid.ToString() -and $data.azure.subscriptionId -eq $sid.ToString()) { $TestUser=$data.azure.testUser }
if ($admin -and $TestUser -and $admin -eq $TestUser) { throw 'El usuario de prueba debe ser distinto a la cuenta Azure.' }
$data.azure=[ordered]@{tenantId=$tid.ToString();subscriptionId=$sid.ToString();admin=$admin;testUser=$TestUser;location=$Location;domain=''}
$temp = Join-Path $dir ('profiles-' + [guid]::NewGuid().ToString() + '.tmp')
try {
    $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $file -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
Write-Host '[OK] Contexto de la suscripción Azure actual guardado localmente. No se alteraron los dos perfiles M365.' -ForegroundColor Green
Write-Host 'Recarga el archivo desde el índice. Verifica la suscripción y cuenta antes de cada demo.'
