# SC-500 Perú · Red: hub-spoke, ASG, NSG, Private Link y Network Watcher
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        $pub=@(Join-Path $HOME '.ssh/id_ed25519.pub'; Join-Path $HOME '.ssh/id_rsa.pub') | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $pub) { throw 'Falta clave SSH pública. Genera una clave para tu cuenta con ssh-keygen antes de la práctica.' }
        Ensure-LabGroup
        $vnets=@(Invoke-AzJson network vnet list -g $Rg)
        if (-not ($vnets | Where-Object name -eq 'vnet-sc500-hub')) { Invoke-Az network vnet create -g $Rg -n vnet-sc500-hub -l $Location --address-prefixes 10.3.0.0/16 --subnet-name AzureFirewallSubnet --subnet-prefixes 10.3.1.0/26 -o none }
        if (-not ($vnets | Where-Object name -eq 'vnet-sc500-spoke')) { Invoke-Az network vnet create -g $Rg -n vnet-sc500-spoke -l $Location --address-prefixes 10.4.0.0/16 --subnet-name workload-subnet --subnet-prefixes 10.4.1.0/24 -o none }
        $hub=Invoke-AzJson network vnet show -g $Rg -n vnet-sc500-hub
        $spoke=Invoke-AzJson network vnet show -g $Rg -n vnet-sc500-spoke
        if (-not @(Invoke-AzJson network vnet peering list -g $Rg --vnet-name $hub.name | Where-Object name -eq 'hub-to-spoke')) { Invoke-Az network vnet peering create -g $Rg --vnet-name $hub.name -n hub-to-spoke --remote-vnet $spoke.id --allow-vnet-access -o none }
        if (-not @(Invoke-AzJson network vnet peering list -g $Rg --vnet-name $spoke.name | Where-Object name -eq 'spoke-to-hub')) { Invoke-Az network vnet peering create -g $Rg --vnet-name $spoke.name -n spoke-to-hub --remote-vnet $hub.id --allow-vnet-access -o none }
        if (-not @(Invoke-AzJson network nic list -g $Rg | Where-Object name -eq 'nic-sc500-ai')) { Invoke-Az network nic create -g $Rg -n nic-sc500-ai -l $Location --vnet-name $spoke.name --subnet workload-subnet -o none }
        if (-not @(Invoke-AzJson vm list -g $Rg | Where-Object name -eq 'vm-sc500-ai')) { Invoke-Az vm create -g $Rg -n vm-sc500-ai --nics nic-sc500-ai --image Ubuntu2204 --size Standard_B2s --admin-username azureuser --authentication-type ssh --ssh-key-values $pub -o none }
        New-LabStorage "stsc500$Suffix"
        Invoke-Az vm list-ip-addresses -g $Rg -n vm-sc500-ai -o table
    }
    'ApplyNSG' {
        Require-LabGroup
        $asg=Invoke-Az network asg create -g $Rg -n asg-ai-inference -l $Location --query id -o tsv
        Invoke-Az network nic ip-config update -g $Rg --nic-name nic-sc500-ai -n ipconfig1 --application-security-groups $asg -o none
        Invoke-Az network nsg create -g $Rg -n nsg-sc500-workload -l $Location -o none
        Invoke-Az network nsg rule create -g $Rg --nsg-name nsg-sc500-workload -n DenyInboundRDP --priority 100 --direction Inbound --access Deny --protocol Tcp --source-address-prefixes Internet --source-port-ranges '*' --destination-asgs $asg --destination-port-ranges 3389 -o none
        Invoke-Az network nsg rule create -g $Rg --nsg-name nsg-sc500-workload -n AllowInboundHTTPS --priority 200 --direction Inbound --access Allow --protocol Tcp --source-address-prefixes VirtualNetwork --source-port-ranges '*' --destination-asgs $asg --destination-port-ranges 443 -o none
        Invoke-Az network vnet subnet update -g $Rg --vnet-name vnet-sc500-spoke -n workload-subnet --network-security-group nsg-sc500-workload -o none
        Invoke-Az network nsg rule list -g $Rg --nsg-name nsg-sc500-workload -o table
    }
    'PrivateLink' {
        Require-LabGroup
        $st=Invoke-AzJson storage account show -g $Rg -n "stsc500$Suffix"
        $spoke=Invoke-AzJson network vnet show -g $Rg -n vnet-sc500-spoke
        $zone='privatelink.blob.core.windows.net'
        if (-not @(Invoke-AzJson network private-dns zone list -g $Rg | Where-Object name -eq $zone)) { Invoke-Az network private-dns zone create -g $Rg -n $zone -o none }
        if (-not @(Invoke-AzJson network private-dns link vnet list -g $Rg -z $zone | Where-Object name -eq 'storage-link')) { Invoke-Az network private-dns link vnet create -g $Rg -z $zone -n storage-link -v $spoke.id -e false -o none }
        if (-not @(Invoke-AzJson network private-endpoint list -g $Rg | Where-Object name -eq 'pe-sc500-storage')) { Invoke-Az network private-endpoint create -g $Rg -n pe-sc500-storage -l $spoke.location --vnet-name $spoke.name --subnet workload-subnet --private-connection-resource-id $st.id --group-id blob --connection-name blob-private -o none }
        if (-not @(Invoke-AzJson network private-endpoint dns-zone-group list -g $Rg --endpoint-name pe-sc500-storage | Where-Object name -eq 'storage-zone-group')) { Invoke-Az network private-endpoint dns-zone-group create -g $Rg --endpoint-name pe-sc500-storage -n storage-zone-group --private-dns-zone $zone --zone-name blob -o none }
        $pe=Invoke-AzJson network private-endpoint show -g $Rg -n pe-sc500-storage
        $status=$pe.privateLinkServiceConnections[0].privateLinkServiceConnectionState.status
        if ($status -ne 'Approved') { throw "PE estado $status; aprobar antes de cerrar red." }
        Invoke-Az storage account update -g $Rg -n $st.name --public-network-access Disabled -o none
        Invoke-Az storage account show -g $Rg -n $st.name --query '{PublicNetwork:publicNetworkAccess}' -o table
    }
    'Validate' {
        Require-LabGroup
        $ip=Invoke-Az vm list-ip-addresses -g $Rg -n vm-sc500-ai --query '[0].virtualMachine.network.privateIpAddresses[0]' -o tsv
        if (-not $ip) { throw 'No hay IP privada de VM.' }
        $rdp=Invoke-AzJson network watcher test-ip-flow -g $Rg --vm vm-sc500-ai --direction Inbound --protocol TCP --local "${ip}:3389" --remote '198.51.100.10:60000'
        $https=Invoke-AzJson network watcher test-ip-flow -g $Rg --vm vm-sc500-ai --direction Inbound --protocol TCP --local "${ip}:443" --remote '10.4.1.250:60000'
        $rdp; $https
        if ($rdp.access -ne 'Deny' -or $https.access -ne 'Allow') { throw 'Reglas efectivas no coinciden; revisar NSG y ASG.' }
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
