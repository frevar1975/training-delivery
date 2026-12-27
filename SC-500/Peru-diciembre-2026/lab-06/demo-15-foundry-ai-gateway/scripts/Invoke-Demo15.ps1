# SC-500 Perú · AI Gateway y seguridad de Foundry
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az resource list --resource-type Microsoft.ApiManagement/service -o table
        Invoke-Az resource list --resource-type Microsoft.CognitiveServices/accounts -o table
        Invoke-Az security pricing list --query "[?contains(name,'AI')].{Plan:name,Tier:pricingTier}" -o table
    }
    default { throw 'Acción no implementada' }
}
