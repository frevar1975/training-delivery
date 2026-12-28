# Compatible con Windows PowerShell 5.1 y PowerShell 7.
# Guarda identificadores locales fuera de Git. No inicia sesión ni modifica tenants.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$CopilotTenantId,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9.-]+\.onmicrosoft\.com$')][string]$CopilotDomain,
    [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$CopilotAdmin,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$CopilotTestUser,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$CopilotComparisonUser,
    [guid]$OldTenantId = [guid]::Empty,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9.-]+\.onmicrosoft\.com$')][string]$OldDomain,
    [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$OldAdmin,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$OldTestUser,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$OldComparisonUser,
    [switch]$UseCurrentAzureContext,
    [ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$AzureTestUser,
    [ValidatePattern('^[a-z0-9]+$')][string]$AzureLocation = 'eastus2',
    [switch]$Force
)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$dir = Join-Path $base 'SC500-Peru'
$file = Join-Path $dir 'profiles.json'
if ((Test-Path -LiteralPath $file) -and -not $Force) {
    throw "Ya existe $file. Se conserva. Para actualizar, revisa el archivo local o ejecuta otra vez con -Force."
}
function New-TenantProfile([guid]$Id,[string]$Domain,[string]$Admin,[string]$TestUser,[string]$ComparisonUser) {
    if ($Id -eq [guid]::Empty) { throw 'Tenant ID vacío.' }
    $users = @(@($Admin,$TestUser,$ComparisonUser) | Where-Object { $_ } | ForEach-Object { $_.ToLowerInvariant() })
    if (@($users | Select-Object -Unique).Count -ne $users.Count) { throw 'Las cuentas de administrador y prueba deben ser distintas.' }
    [ordered]@{tenantId=$Id.ToString();domain=$Domain;admin=$Admin;testUser=$TestUser;comparisonUser=$ComparisonUser}
}
if ($OldTenantId -eq [guid]::Empty) {
    Write-Host '[INFO] Resolviendo el Tenant ID antiguo desde los metadatos públicos de Microsoft (sin autenticación).'
    try {
        $metadata = Invoke-RestMethod -Method Get -Uri "https://login.microsoftonline.com/$OldDomain/v2.0/.well-known/openid-configuration" -TimeoutSec 20
        if ($metadata.issuer -notmatch '^https://login\.microsoftonline\.com/([0-9a-fA-F-]{36})/v2\.0/?$') { throw 'Emisor OIDC no reconocido.' }
        $OldTenantId = [guid]$Matches[1]
    } catch {
        throw "No se pudo resolver el tenant antiguo. Comprueba el dominio o proporciona -OldTenantId con su GUID de Entra. $($_.Exception.Message)"
    }
}
if ($CopilotTenantId -eq $OldTenantId) { throw 'Los dos perfiles deben corresponder a tenants distintos.' }
$copilot = New-TenantProfile $CopilotTenantId $CopilotDomain $CopilotAdmin $CopilotTestUser $CopilotComparisonUser
$antiguo = New-TenantProfile $OldTenantId $OldDomain $OldAdmin $OldTestUser $OldComparisonUser
$azure = $null
if ($UseCurrentAzureContext) {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Azure CLI no disponible; omite -UseCurrentAzureContext para guardar solo los tenants.' }
    $result = az account show --output json
    if ($LASTEXITCODE -ne 0) { throw 'No hay contexto Azure CLI. Omite -UseCurrentAzureContext o selecciona la suscripción autorizada antes de repetir.' }
    $account = $result | ConvertFrom-Json
    if ($account.state -ne 'Enabled') { throw 'La suscripción actual no está Enabled.' }
    $tid = [guid]$account.tenantId
    $sid = [guid]$account.id
    if ($tid -eq [guid]::Empty -or $sid -eq [guid]::Empty) { throw 'Contexto Azure incompleto.' }
    if ($tid -eq $CopilotTenantId -or $tid -eq $OldTenantId) { throw 'TENANT AZURE debe ser un tercer directorio independiente.' }
    foreach ($domain in @($CopilotDomain,$OldDomain)) {
        if ($AzureTestUser -and $AzureTestUser.EndsWith('@'+$domain,[StringComparison]::OrdinalIgnoreCase)) { throw 'No copies un usuario M365 al perfil Azure.' }
    }
    $azureAdmin = if ($account.user.name -match '^[^\s@]+@[^\s@]+$') { $account.user.name } else { '' }
    $azure = [ordered]@{tenantId=$tid.ToString();subscriptionId=$sid.ToString();admin=$azureAdmin;testUser=$AzureTestUser;location=$AzureLocation;domain=''}
    Write-Host '[INFO] Se guardará el contexto Azure CLI actual (solo lectura de sesión local).'
} elseif ((Test-Path -LiteralPath $file) -and $Force) {
    # Evita perder una suscripción ya configurada al actualizar solo las cuentas M365.
    $previous = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
    if ($previous.schemaVersion -eq 1 -and $previous.azure) { $azure = $previous.azure }
}
$data = [ordered]@{schemaVersion=1;tenants=[ordered]@{copilot=$copilot;antiguo=$antiguo};azure=$azure}
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$temp = Join-Path $dir ('profiles-' + [guid]::NewGuid().ToString() + '.tmp')
try {
    $data | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $file -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
Write-Host "[OK] Archivo privado: $file" -ForegroundColor Green
Write-Host 'TENANT COPILOT MCT (nuevo) y TENANT ANTIGUO (AB-650) guardados. Los usuarios se validan al ejecutar los labs; aquí no se autentican.'
Write-Host 'No se guardaron contraseñas, tokens ni claves; no se modificó ningún tenant. Reinicia Start-SC500.cmd y actualiza el navegador.'
