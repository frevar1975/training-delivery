# SC-500 Perú · Seguridad de identidades de agente con Entra y Defender XDR
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az ad sp list --query '[].{Name:displayName,Type:servicePrincipalType,AppId:appId}' -o table
    }
    default { throw 'Acción no implementada' }
}
