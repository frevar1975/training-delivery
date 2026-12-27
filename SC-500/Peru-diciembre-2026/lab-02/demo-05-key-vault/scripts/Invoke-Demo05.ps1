# SC-500 Perú · Guardar y recuperar un secreto
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        $id = New-LabVault "kv-sc500-$Suffix"
        Invoke-Az keyvault show -g $Rg -n "kv-sc500-$Suffix" --query '{Name:name,RBAC:properties.enableRbacAuthorization}' -o table
    }
    'Grant' {
        Require-LabGroup
        $id = Invoke-Az keyvault show -g $Rg -n "kv-sc500-$Suffix" --query id -o tsv
        $me = Invoke-Az ad signed-in-user show --query id -o tsv
        Ensure-Role $me User 'Key Vault Secrets Officer' $id
    }
    'Seed' {
        Require-LabGroup
        Invoke-Az keyvault secret set --vault-name "kv-sc500-$Suffix" -n demo-secret --value 'SC500-TRAINING-ONLY' --query id -o tsv
    }
    'Validate' {
        Require-LabGroup
        Invoke-Az keyvault secret show --vault-name "kv-sc500-$Suffix" -n demo-secret --query '{Id:id,Enabled:attributes.enabled}' -o table
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
