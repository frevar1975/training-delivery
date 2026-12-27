# SC-500 Perú · Microsoft Security Copilot: investigación con evidencia
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az resource list --query "[?contains(type,'Microsoft.SecurityCopilot')].{Name:name,Type:type,Group:resourceGroup}" -o table
    }
    default { throw 'Acción no implementada' }
}
