# SC-500 Perú · App Services, WAF y API Management
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az webapp list --query '[].{Name:name,Group:resourceGroup,Https:httpsOnly,State:state}' -o table
        Invoke-Az resource list --resource-type Microsoft.ApiManagement/service -o table
        Invoke-Az resource list --resource-type Microsoft.Network/applicationGateways -o table
    }
    default { throw 'Acción no implementada' }
}
