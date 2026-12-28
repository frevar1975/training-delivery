# SC-500 · PPT 07 · Azure Arc. Onboarding manual en un servidor de laboratorio externo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        foreach ($provider in @('Microsoft.HybridCompute','Microsoft.GuestConfiguration','Microsoft.HybridConnectivity')) {
            Invoke-Az provider show -n $provider --query '{Provider:namespace,Status:registrationState}' -o table
        }
        Write-Info 'No se registran proveedores ni se instala un agente automáticamente.'
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table }
    }
    'Prepare' {
        Ensure-LabGroup
        Write-Info 'Usa Azure Arc > Machines > Add/Create > Add a machine; elige este grupo y el directorio Azure autorizado.'
        Write-Warn 'Ejecuta el script generado por Azure solo en una VM externa desechable compatible, no en el equipo instructor ni en las VM de Azure de otras demos.'
    }
    'Validate' {
        Require-LabGroup
        $machines=@(Invoke-AzJson resource list -g $Rg --resource-type Microsoft.HybridCompute/machines)
        if ($machines.Count -eq 0) { Write-Warn 'Sin servidores conectados. Onboarding pendiente; no se certifica Arc.'; break }
        foreach ($machine in $machines) {
            Invoke-Az resource show --ids $machine.id --query '{Name:name,Status:properties.status,Agent:properties.agentVersion,OS:properties.osName}' -o table
        }
        Write-Info 'Comprueba Connected y azcmagent show en el servidor externo; una extensión o política no se instala por este script.'
    }
    'Cleanup' {
        if (Get-LabGroup) {
            if (@(Invoke-AzJson resource list -g $Rg --resource-type Microsoft.HybridCompute/machines).Count) { throw 'Desconecta primero cada servidor de práctica mediante azcmagent disconnect y comprueba la eliminación del recurso Arc; no borrar el grupo con máquinas aún registradas.' }
            Remove-LabGroup
        }
    }
    default { throw 'Acción no implementada.' }
}
