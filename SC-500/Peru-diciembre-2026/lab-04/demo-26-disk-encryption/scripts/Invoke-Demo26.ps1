# SC-500 · PPT 07 · SSE PMK vs CMK. Solo discos vacíos sin adjuntar.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
$vaultName="kv-sc500-$Suffix"
$desName='des-sc500-cmk'
function Show-LabDisks {
    Invoke-Az disk list -g $Rg --query '[].{Disk:name,Encryption:encryption.type,DES:encryption.diskEncryptionSetId,State:diskState}' -o json
}
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table; Show-LabDisks }
        else { Write-Info 'Grupo dedicado aún no creado.' }
    }
    'Prepare' {
        Ensure-LabGroup
        if (-not @(Invoke-AzJson disk list -g $Rg | Where-Object name -eq 'disk-sc500-pmk')) {
            Invoke-Az disk create -g $Rg -n disk-sc500-pmk -l $Location --size-gb 4 --sku Standard_LRS --encryption-type EncryptionAtRestWithPlatformKey -o none
        }
        if (-not @(Invoke-AzJson keyvault list -g $Rg | Where-Object name -eq $vaultName)) {
            Invoke-Az keyvault create -g $Rg -n $vaultName -l $Location --enable-rbac-authorization true --enable-purge-protection true --retention-days 7 -o none
        }
        $vault=Invoke-AzJson keyvault show -g $Rg -n $vaultName
        if (-not $vault.properties.enableRbacAuthorization -or -not $vault.properties.enablePurgeProtection) { throw 'Vault no cumple RBAC y protección de purga; no modificar.' }
        $me=Invoke-AzJson ad signed-in-user show
        Ensure-Role $me.id User 'Key Vault Crypto Officer' $vault.id
        Write-Info 'RBAC puede tardar varios minutos. El vault queda protegido de purga; no intentes purgarlo al limpiar.'
    }
    'ConfigureKey' {
        Require-LabGroup
        $vault=Invoke-AzJson keyvault show -g $Rg -n $vaultName
        if (-not $vault.properties.enableRbacAuthorization -or -not $vault.properties.enablePurgeProtection) { throw 'Vault no cumple requisitos.' }
        if (-not @(Invoke-AzJson keyvault key list --vault-name $vaultName | Where-Object { $_.kid -match '/keys/sc500-disk-key(/[^/]+)?$' })) {
            Invoke-Az keyvault key create --vault-name $vaultName -n sc500-disk-key --kty RSA --size 2048 -o none
        }
        $keyUrl=Invoke-Az keyvault key show --vault-name $vaultName -n sc500-disk-key --query key.kid -o tsv
        if (-not $keyUrl) { throw 'Clave no encontrada; revisa RBAC y red.' }
        if (-not @(Invoke-AzJson disk-encryption-set list -g $Rg | Where-Object name -eq $desName)) {
            Invoke-Az disk-encryption-set create -g $Rg -n $desName -l $Location --source-vault $vault.id --key-url $keyUrl --encryption-type EncryptionAtRestWithCustomerKey -o none
        }
        $des=Invoke-AzJson disk-encryption-set show -g $Rg -n $desName
        if ($des.activeKey.sourceVault.id -ne $vault.id -or $des.activeKey.keyUrl -ne $keyUrl -or $des.encryptionType -ne 'EncryptionAtRestWithCustomerKey') { throw 'DES no corresponde a la clave de esta práctica.' }
        Ensure-Role $des.identity.principalId ServicePrincipal 'Key Vault Crypto Service Encryption User' $vault.id
        Write-Info 'Espera propagación RBAC antes del paso CreateCmkDisk; no exportes la clave.'
    }
    'CreateCmkDisk' {
        Require-LabGroup
        $des=Invoke-AzJson disk-encryption-set show -g $Rg -n $desName
        if (-not @(Invoke-AzJson disk list -g $Rg | Where-Object name -eq 'disk-sc500-cmk')) {
            Invoke-Az disk create -g $Rg -n disk-sc500-cmk -l $Location --size-gb 4 --sku Standard_LRS --encryption-type EncryptionAtRestWithCustomerKey --disk-encryption-set $des.id -o none
        }
        Show-LabDisks
    }
    'Validate' {
        Require-LabGroup
        $pmk=Invoke-AzJson disk show -g $Rg -n disk-sc500-pmk
        $cmk=Invoke-AzJson disk show -g $Rg -n disk-sc500-cmk
        $des=Invoke-AzJson disk-encryption-set show -g $Rg -n $desName
        Show-LabDisks
        if ($pmk.encryption.type -ne 'EncryptionAtRestWithPlatformKey' -or $cmk.encryption.type -ne 'EncryptionAtRestWithCustomerKey' -or $cmk.encryption.diskEncryptionSetId -ne $des.id -or $pmk.diskState -ne 'Unattached' -or $cmk.diskState -ne 'Unattached') { throw 'Cifrado o estado de los dos discos no coincide con lo esperado.' }
        Write-Ok 'PMK y CMK comprobados por propiedades ARM; no se conectaron ni modificaron discos de VM.'
    }
    'Cleanup' {
        # Eliminar antes discos (si siguen sin adjuntar), después DES, conservar protección de purga.
        if (Get-LabGroup) {
            $disks=@(Invoke-AzJson disk list -g $Rg)
            if (@($disks | Where-Object { $_.diskState -ne 'Unattached' -or $_.name -notin @('disk-sc500-pmk','disk-sc500-cmk') }).Count) { throw 'Hay discos ajenos o adjuntos; no limpiar.' }
            foreach ($disk in $disks) { Invoke-Az disk delete --ids $disk.id --yes -o none }
            Remove-LabGroup
        }
    }
    default { throw 'Acción no implementada.' }
}
