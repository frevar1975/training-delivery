# SC-500 Perú · Microsoft Sentinel: recolección y automatización
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az monitor log-analytics workspace list --query '[].{Name:name,Group:resourceGroup,CustomerId:customerId}' -o table
    }
    default { throw 'Acción no implementada' }
}
