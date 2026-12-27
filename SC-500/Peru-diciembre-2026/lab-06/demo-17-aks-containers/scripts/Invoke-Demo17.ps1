# SC-500 Perú · AKS, ACR y Defender for Containers
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az aks list --query '[].{Name:name,Group:resourceGroup,Provisioning:provisioningState}' -o table
        Invoke-Az acr list --query '[].{Name:name,Group:resourceGroup,Admin:adminUserEnabled,Public:publicNetworkAccess}' -o table
        Invoke-Az security pricing show -n Containers --query '{Name:name,Tier:pricingTier}' -o table
    }
    default { throw 'Acción no implementada' }
}
