# SC-500 · PPT 07 · JIT y Trusted Launch. Ejecutar mediante Invoke-SC500Demo.ps1.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
function Show-ServerPlan {
    Invoke-Az security pricing show -n VirtualMachines --query '{Plan:pricingTier,Subplan:subPlan}' -o table
    Write-Info 'JIT requiere Defender for Servers Plan 2. No se habilita ni cambia el plan desde este script.'
}
switch ($Action) {
    'Inspect' {
        Show-ServerPlan
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table }
        else { Write-Info 'Grupo dedicado aún no creado; no se toca la VM del Demo 12.' }
    }
    'Prepare' {
        $pub=@(Join-Path $HOME '.ssh/id_ed25519.pub'; Join-Path $HOME '.ssh/id_rsa.pub') | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $pub) { throw 'Falta clave SSH pública. Genera una con ssh-keygen y conserva la privada local.' }
        Ensure-LabGroup
        if (-not @(Invoke-AzJson network vnet list -g $Rg | Where-Object name -eq 'vnet-sc500-jit')) {
            Invoke-Az network vnet create -g $Rg -n vnet-sc500-jit -l $Location --address-prefixes 10.23.0.0/16 --subnet-name workloads --subnet-prefixes 10.23.1.0/24 -o none
        }
        if (-not @(Invoke-AzJson network nsg list -g $Rg | Where-Object name -eq 'nsg-sc500-jit')) {
            Invoke-Az network nsg create -g $Rg -n nsg-sc500-jit -l $Location -o none
        }
        if (-not @(Invoke-AzJson network nic list -g $Rg | Where-Object name -eq 'nic-sc500-jit')) {
            Invoke-Az network nic create -g $Rg -n nic-sc500-jit -l $Location --vnet-name vnet-sc500-jit --subnet workloads --network-security-group nsg-sc500-jit -o none
        }
        $nic=Invoke-AzJson network nic show -g $Rg -n nic-sc500-jit
        if (@($nic.ipConfigurations | Where-Object { $_.PSObject.Properties['publicIPAddress'] -and $_.publicIPAddress }).Count) { throw 'NIC tiene IP pública; no continuar.' }
        if (-not @(Invoke-AzJson vm list -g $Rg | Where-Object name -eq 'vm-sc500-jit')) {
            Invoke-Az vm create -g $Rg -n vm-sc500-jit -l $Location --nics $nic.id --image 'Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest' --size Standard_B2s --admin-username azureuser --authentication-type ssh --ssh-key-values $pub --security-type TrustedLaunch --enable-secure-boot true --enable-vtpm true -o none
        }
        Invoke-Az vm show -g $Rg -n vm-sc500-jit --query '{VM:name,Security:securityProfile.securityType,SecureBoot:securityProfile.uefiSettings.secureBootEnabled,vTPM:securityProfile.uefiSettings.vTpmEnabled}' -o table
    }
    'Probe' {
        Require-LabGroup
        $ip=Invoke-Az network nic show -g $Rg -n nic-sc500-jit --query 'ipConfigurations[0].privateIPAddress' -o tsv
        if (-not $ip) { throw 'No hay IP privada.' }
        Write-Info 'Prueba de reglas NSG (no es conexión SSH real): origen de documentación 198.51.100.10, destino TCP 22.'
        Invoke-Az network watcher test-ip-flow -g $Rg --vm vm-sc500-jit --direction Inbound --protocol TCP --local "${ip}:22" --remote '198.51.100.10:60000' -o json
        Invoke-Az network nsg rule list -g $Rg --nsg-name nsg-sc500-jit -o table
        Write-Info 'Antes/después: registra access y ruleName; si no cambia, revisa JIT, origen y prioridades. Ninguna IP pública se agrega.'
    }
    'Cleanup' {
        Write-Warn 'Antes de eliminar, retira en el portal la entrada JIT de vm-sc500-jit si se configuró; no elimines políticas compartidas.'
        if ((Read-Host 'Confirma que no queda entrada JIT de esta VM (o nunca se habilitó). Escribe JIT-REVISADO') -cne 'JIT-REVISADO') { throw 'Limpieza cancelada.' }
        Remove-LabGroup
    }
    default { throw 'Acción no implementada.' }
}
