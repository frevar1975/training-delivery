# SC-500 Perú · Resource Locks: CanNotDelete / ReadOnly
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        Ensure-LabGroup
        Invoke-Az network nsg create -g $Rg -n nsg-sc500-lock -l $Location --tags CentroCosto=Finanzas Fase=Inicial -o none
        Invoke-Az lock create -n sc500-delete -g $Rg --resource-type Microsoft.Network/networkSecurityGroups --resource-name nsg-sc500-lock --lock-type CanNotDelete -o table
    }
    'TestDelete' {
        Require-LabGroup
        $nsg = Invoke-AzJson network nsg show -g $Rg -n nsg-sc500-lock
        if ($nsg.subnets -or $nsg.networkInterfaces) { throw 'NSG asociado a recursos; detener.' }
        $lock = Invoke-AzJson lock show -n sc500-delete -g $Rg --resource-type Microsoft.Network/networkSecurityGroups --resource-name nsg-sc500-lock
        if ($lock.level -ne 'CanNotDelete') { throw 'No se verificó el lock.' }
        Test-ExpectedAzError @('network','nsg','delete','-g',$Rg,'-n','nsg-sc500-lock') 'ScopeLocked|Locked'
        Invoke-Az network nsg update -g $Rg -n nsg-sc500-lock --set tags.Fase=Revisado --query tags -o json
    }
    'ReadOnly' {
        Require-LabGroup
        Invoke-Az lock create -n sc500-read -g $Rg --resource-type Microsoft.Network/networkSecurityGroups --resource-name nsg-sc500-lock --lock-type ReadOnly -o none
        Test-ExpectedAzError @('network','nsg','update','-g',$Rg,'-n','nsg-sc500-lock','--set','tags.Fase=Aprobado','-o','none') 'ScopeLocked|Locked'
        Invoke-Az network nsg show -g $Rg -n nsg-sc500-lock --query tags -o json
    }
    'Remediate' {
        Require-LabGroup
        Invoke-Az lock delete -n sc500-read -g $Rg --resource-type Microsoft.Network/networkSecurityGroups --resource-name nsg-sc500-lock
        Invoke-Az network nsg update -g $Rg -n nsg-sc500-lock --set tags.Fase=Aprobado --query tags -o json
    }
    'Cleanup' {
        Require-LabGroup
        $locks = @(Invoke-AzJson lock list -g $Rg --resource-type Microsoft.Network/networkSecurityGroups --resource-name nsg-sc500-lock | Where-Object { $_.name -in 'sc500-read','sc500-delete' -and $_.id -like "$Scope/providers/Microsoft.Network/networkSecurityGroups/nsg-sc500-lock/providers/*" })
        foreach($lock in $locks) { Invoke-Az lock delete --ids $lock.id }
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
