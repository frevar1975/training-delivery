# Lectura local. No autentica ni imprime identificadores si se captura el resultado.
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('copilot','antiguo','azure')][string]$Profile)
$ErrorActionPreference='Stop'
$base = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$file = Join-Path (Join-Path $base 'SC500-Peru') 'profiles.json'
if (-not (Test-Path -LiteralPath $file)) { throw 'No existe el archivo privado. Ejecuta Initialize-SC500Profiles.ps1 una vez y reinicia el índice.' }
$data = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
if ($data.schemaVersion -ne 1) { throw 'Versión de archivo de perfiles no compatible.' }
$p = if ($Profile -eq 'azure') { $data.azure } else { $data.tenants.$Profile }
if (-not $p -or -not $p.tenantId -or [guid]$p.tenantId -eq [guid]::Empty) { throw "Perfil $Profile incompleto. Corrige el archivo privado." }
if ($Profile -eq 'azure') {
    if (-not $p.subscriptionId -or [guid]$p.subscriptionId -eq [guid]::Empty) { throw 'Suscripción Azure no configurada.' }
} else {
    if ($p.admin -notmatch '^[^\s@]+@[^\s@]+$') { throw 'UPN administrador no válido.' }
    $otherKey = if ($Profile -eq 'copilot') {'antiguo'} else {'copilot'}
    if ($p.tenantId -eq $data.tenants.$otherKey.tenantId) { throw 'Los dos perfiles de identidad contienen el mismo Tenant ID; detente.' }
    $users = @(@($p.admin,$p.testUser,$p.comparisonUser) | Where-Object { $_ } | ForEach-Object { $_.ToLowerInvariant() })
    if (@($users | Select-Object -Unique).Count -ne $users.Count) { throw 'Administrador y usuarios test deben ser distintos.' }
}
$p
