# SC-500 Perú · Proteger Azure SQL: Entra, auditoría y Private Endpoint
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        Ensure-LabGroup
        if (-not @(Invoke-AzJson network vnet list -g $Rg | Where-Object name -eq 'vnet-sc500-sql')) {
          Invoke-Az network vnet create -g $Rg -n vnet-sc500-sql -l $Location --address-prefixes 10.40.0.0/16 --subnet-name snet-private --subnet-prefixes 10.40.1.0/24 -o none
        }
        if (-not @(Invoke-AzJson monitor log-analytics workspace list -g $Rg | Where-Object name -eq 'law-sc500-sql')) { Invoke-Az monitor log-analytics workspace create -g $Rg -n law-sc500-sql -l $Location -o none }
        Write-Info "Crea servidor sql-sc500-$Suffix y base ai-workload-db en el RG marcado."
    }
    'PrivateLink' {
        Require-LabGroup
        $server=Invoke-AzJson sql server show -g $Rg -n "sql-sc500-$Suffix"
        $vnet=Invoke-AzJson network vnet show -g $Rg -n vnet-sc500-sql
        $zone='privatelink.database.windows.net'
        if (-not @(Invoke-AzJson network private-dns zone list -g $Rg | Where-Object name -eq $zone)) { Invoke-Az network private-dns zone create -g $Rg -n $zone -o none }
        if (-not @(Invoke-AzJson network private-dns link vnet list -g $Rg -z $zone | Where-Object name -eq 'sql-link')) { Invoke-Az network private-dns link vnet create -g $Rg -z $zone -n sql-link -v $vnet.id -e false -o none }
        if (-not @(Invoke-AzJson network private-endpoint list -g $Rg | Where-Object name -eq 'pe-sc500-sql')) { Invoke-Az network private-endpoint create -g $Rg -n pe-sc500-sql -l $vnet.location --vnet-name $vnet.name --subnet snet-private --private-connection-resource-id $server.id --group-id sqlServer --connection-name sql-private -o none }
        if (-not @(Invoke-AzJson network private-endpoint dns-zone-group list -g $Rg --endpoint-name pe-sc500-sql | Where-Object name -eq 'sql-zone-group')) { Invoke-Az network private-endpoint dns-zone-group create -g $Rg --endpoint-name pe-sc500-sql -n sql-zone-group --private-dns-zone $zone --zone-name sql -o none }
        Invoke-Az network private-endpoint show -g $Rg -n pe-sc500-sql --query 'privateLinkServiceConnections[].privateLinkServiceConnectionState.status' -o table
    }
    'Validate' {
        Require-LabGroup
        Invoke-Az sql server show -g $Rg -n "sql-sc500-$Suffix" --query '{Name:name,PublicNetworkAccess:publicNetworkAccess}' -o table
        Invoke-Az sql db show -g $Rg -s "sql-sc500-$Suffix" -n ai-workload-db --query '{Name:name,Status:status}' -o table
        Invoke-Az network private-endpoint show -g $Rg -n pe-sc500-sql --query 'privateLinkServiceConnections[].privateLinkServiceConnectionState.status' -o table
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
