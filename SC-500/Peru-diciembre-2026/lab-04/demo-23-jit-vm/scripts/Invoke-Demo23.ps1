# SC-500 · PPT 07 · Ciclo temporal P2 + JIT. Ejecutar mediante Invoke-SC500Demo.ps1.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
$stateBase=if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME '.config' }
$stateDir=Join-Path $stateBase 'SC500-Peru'
$stateFile=Join-Path $stateDir "jit-plan-$Suffix.json"
$source='198.51.100.10'
$otherSource='203.0.113.10'
$apiVersion='2015-06-01-preview'
$vmName='vm-sc500-jit'
function Get-Plan { Invoke-AzJson security pricing show -n VirtualMachines }
function Show-ServerPlan {
    Invoke-Az security pricing show -n VirtualMachines --query '{Plan:pricingTier,Subplan:subPlan,Trial:freeTrialRemainingTime,Extensions:extensions}' -o json
    Write-Info 'JIT requiere Defender for Servers P2 a nivel de suscripción. Free no habilita JIT.'
}
function Get-OtherServerResources {
    $types=@('Microsoft.Compute/virtualMachines','Microsoft.Compute/virtualMachineScaleSets','Microsoft.HybridCompute/machines','Microsoft.Security/securityConnectors')
    @(Invoke-AzJson resource list --query '[].{name:name,type:type,resourceGroup:resourceGroup,id:id}' | Where-Object {
        $_.type -in $types -and -not ($_.type -eq 'Microsoft.Compute/virtualMachines' -and $_.name -eq $vmName -and $_.resourceGroup -eq $Rg)
    })
}
function Assert-NoOtherServers {
    # El grupo de la demo, si existe, también debe ser nuestro.
    $null=Get-LabGroup
    $others=@(Get-OtherServerResources)
    if ($others.Count) {
        $others | Select-Object name,type,resourceGroup | Format-Table -AutoSize | Out-Host
        throw 'Se detectaron otros servidores/conectores. No cambiar un plan de suscripción que puede afectarlos.'
    }
    Write-Ok 'Sin otras VM, VMSS, Arc ni securityConnectors visibles. La inscripción directa MDE se verifica además en el portal.'
}
function Get-Journal {
    if (-not (Test-Path -LiteralPath $stateFile)) { return $null }
    $j=Get-Content -LiteralPath $stateFile -Raw | ConvertFrom-Json
    if ($j.tenantId -ne $TenantId -or $j.subscriptionId -ne $SubscriptionId -or $j.group -ne $Rg -or $j.originalTier -ne 'Free') {
        throw 'Registro local de recuperación no coincide. No cambiar el plan; revisar el archivo privado.'
    }
    return $j
}
function Save-Journal([string]$origin) {
    if (Get-Journal) { return }
    New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
    $j=[ordered]@{tenantId=$TenantId;subscriptionId=$SubscriptionId;group=$Rg;originalTier='Free';origin=$origin;recordedUtc=[DateTime]::UtcNow.ToString('o')}
    # Guardar antes del cambio: si CLI falla o se cierra la consola, queda evidencia de recuperación.
    New-Item -ItemType File -Path $stateFile -Value ($j | ConvertTo-Json -Compress) -ErrorAction Stop | Out-Null
    Write-Info "Registro privado de reversión guardado: $stateFile"
}
function Require-P2 {
    $p=Get-Plan
    if ($p.pricingTier -ne 'Standard' -or $p.subPlan -ne 'P2') { throw 'Plan 2 todavía no está activo. Ejecuta EnableP2 con autorización; no crear la VM aún.' }
    if (-not (Get-Journal)) { throw 'P2 no está registrado para este ejercicio. Ejecuta EnableP2; si ya existía, se exige adopción explícita o se detiene.' }
}
function Get-LabVmAndNic {
    Require-LabGroup
    $vm=Invoke-AzJson vm show -g $Rg -n $vmName
    $nic=Invoke-AzJson network nic show -g $Rg -n nic-sc500-jit
    $nsg=Invoke-AzJson network nsg show -g $Rg -n nsg-sc500-jit
    if (@($vm.networkProfile.networkInterfaces).Count -ne 1 -or $vm.networkProfile.networkInterfaces[0].id -ne $nic.id) { throw 'La VM no usa únicamente la NIC del lab.' }
    if (@($nic.ipConfigurations).Count -ne 1 -or @($nic.ipConfigurations | Where-Object { $_.PSObject.Properties['publicIPAddress'] -and $_.publicIPAddress }).Count) { throw 'NIC no es privada o tiene configuración adicional; detener.' }
    if (-not $nic.PSObject.Properties['networkSecurityGroup'] -or -not $nic.networkSecurityGroup -or $nic.networkSecurityGroup.id -ne $nsg.id) { throw 'La NIC no tiene el NSG dedicado.' }
    $expectedSubnet="$Scope/providers/Microsoft.Network/virtualNetworks/vnet-sc500-jit/subnets/workloads"
    if ($nic.ipConfigurations[0].subnet.id -ne $expectedSubnet) { throw 'NIC fuera de la subred dedicada.' }
    [pscustomobject]@{vm=$vm;nic=$nic;privateIp=$nic.ipConfigurations[0].privateIPAddress}
}
function Get-JitEndpoints {
    $locations=@(Invoke-AzJson security location list --query '[].name')
    if ($locations.Count -ne 1 -or $locations[0] -notmatch '^[a-z0-9]+$') { throw 'No se pudo determinar una única región de datos de Defender; usa la alternativa Portal sin adivinar región.' }
    $base="https://management.azure.com$Scope/providers/Microsoft.Security/locations/$($locations[0])/jitNetworkAccessPolicies"
    [pscustomobject]@{list="$($base)?api-version=$apiVersion";policy="$base/default";get="$base/default?api-version=$apiVersion";init="$base/default/initiate?api-version=$apiVersion"}
}
function Get-JitPolicy($endpoints,$vm) {
    $list=Invoke-AzJson rest --method get --url $endpoints.list
    $policies=@($list.value | Where-Object { $_ })
    if ($policies.Count -eq 0) { return $null }
    if ($policies.Count -ne 1 -or $policies[0].name -ne 'default' -or $policies[0].id -ne ($endpoints.policy -replace '^https://management.azure.com','')) { throw 'Hay una política JIT inesperada en este grupo; no modificarla.' }
    $p=$policies[0]
    if (@($p.properties.virtualMachines).Count -ne 1 -or $p.properties.virtualMachines[0].id -ne $vm.id) { throw 'La política JIT no corresponde exclusivamente a vm-sc500-jit.' }
    $p
}
function Assert-JitPort($p) {
    $ports=@($p.properties.virtualMachines[0].ports)
    if ($ports.Count -ne 1 -or $ports[0].number -ne 22 -or $ports[0].protocol -ne 'TCP') { throw 'La política JIT no está limitada exclusivamente a TCP/22.' }
    $port=$ports[0]
    $prefix=@()
    if ($port.PSObject.Properties['allowedSourceAddressPrefix'] -and $port.allowedSourceAddressPrefix) { $prefix+=@($port.allowedSourceAddressPrefix) }
    if ($port.PSObject.Properties['allowedSourceAddressPrefixes'] -and $port.allowedSourceAddressPrefixes) { $prefix+=@($port.allowedSourceAddressPrefixes) }
    if ($prefix.Count -ne 1 -or $prefix[0] -notin @($source,"$source/32") -or [System.Xml.XmlConvert]::ToTimeSpan($port.maxRequestAccessDuration) -ne [TimeSpan]::FromMinutes(5)) { throw 'JIT no limita el origen a la IP de documentación y cinco minutos. No solicitar acceso.' }
}
function Invoke-RestJsonBody([string]$method,[string]$url,$body) {
    $tmp=New-TemporaryFile
    try {
        $body | ConvertTo-Json -Depth 12 -Compress | Set-Content -LiteralPath $tmp.FullName -Encoding utf8NoBOM
        Invoke-Az rest --method $method --url $url --headers 'Content-Type=application/json' --body "@$($tmp.FullName)" -o json
    } finally { Remove-Item -LiteralPath $tmp.FullName -Force }
}
function Test-LabFlow([string]$expected) {
    $target=Get-LabVmAndNic
    if (-not $target.privateIp) { throw 'No hay IP privada.' }
    Write-Info 'IP flow verify = simulación de reglas NSG; no se abre acceso SSH real desde Internet.'
    $a=Invoke-AzJson network watcher test-ip-flow -g $Rg --vm $vmName --direction Inbound --protocol TCP --local "$($target.privateIp):22" --remote "${source}:60000"
    $b=Invoke-AzJson network watcher test-ip-flow -g $Rg --vm $vmName --direction Inbound --protocol TCP --local "$($target.privateIp):22" --remote "${otherSource}:60000"
    @([pscustomobject]@{Origen=$source;Resultado=$a.access;Regla=$a.ruleName},[pscustomobject]@{Origen=$otherSource;Resultado=$b.access;Regla=$b.ruleName}) | Format-Table -AutoSize
    if ($b.access -ne 'Deny') { throw 'El origen no autorizado no está bloqueado. Revisa reglas; no solicites otra ventana.' }
    if ($expected -and $a.access -ne $expected) { throw "Se esperaba $expected, se observó $($a.access). Comprueba propagación, origen y expiración; repite la misma prueba, no abras Any." }
}
switch ($Action) {
    'Inspect' {
        Show-ServerPlan
        $others=@(Get-OtherServerResources)
        if ($others.Count) { $others | Select-Object name,type,resourceGroup | Format-Table -AutoSize; Write-Warn 'Hay otros recursos; no habilitar P2 automáticamente.' }
        else { Write-Ok 'Sin otros servidores/conectores visibles en la consulta ARM.' }
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo dedicado aún no creado.' }
        if (Get-Journal) { Write-Warn 'Existe registro de reversión; finalizar con RestoreFree.' }
        else { Write-Info 'Sin registro de reversión activo.' }
        $pub=@(Join-Path $HOME '.ssh/id_ed25519.pub'; Join-Path $HOME '.ssh/id_rsa.pub') | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $pub) { Write-Warn 'Falta clave SSH pública: genera una con ssh-keygen -t ed25519 antes de Prepare.' } else { Write-Ok 'Clave pública SSH existente (solo comprobación de archivo).' }
    }
    'EnableP2' {
        Assert-NoOtherServers
        # Verificar clave antes de iniciar el plan de pago.
        $pub=@(Join-Path $HOME '.ssh/id_ed25519.pub'; Join-Path $HOME '.ssh/id_rsa.pub') | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $pub) { throw 'Falta clave SSH pública. Ejecuta ssh-keygen -t ed25519 antes de habilitar P2.' }
        $p=Get-Plan
        if ($p.pricingTier -eq 'Standard' -and $p.subPlan -eq 'P2') {
            if (Get-Journal) { Write-Ok 'P2 ya está activo y registrado; no se modifica.'; break }
            Write-Warn 'P2 ya estaba activo y no existe registro del lab. No desactivar al final un plan ajeno.'
            if ((Read-Host 'SOLO si tú lo activaste para este laboratorio, partiendo de Free, y revisaste otros servidores/direct onboarding MDE y costo, escribe ADOPTAR-P2-DEMO23') -cne 'ADOPTAR-P2-DEMO23') { throw 'No se adoptó el plan. Ningún cambio.' }
            Save-Journal 'ExplicitAdoption'
            break
        }
        if ($p.pricingTier -ne 'Free') { throw 'El plan actual no es Free. Esta adaptación solo restaura Free; no cambiar otro plan.' }
        Write-Warn 'P2 es de pago, a nivel de suscripción. Revisa saldo, límites y posibles cargos adicionales; no se elimina el límite de gasto ni se habilitan otros planes.'
        if ((Read-Host 'Confirma saldo suficiente, suscripción de práctica, ausencia de inscripción directa MDE ajena y autorización temporal de P2. Escribe ACEPTO-P2-TEMPORAL') -cne 'ACEPTO-P2-TEMPORAL') { throw 'Activación cancelada.' }
        Save-Journal 'FreeToP2'
        Invoke-Az security pricing create -n VirtualMachines --tier standard --subplan P2 --extensions name=AgentlessVmScanning isEnabled=True --subscription $SubscriptionId -o none
        $p=Get-Plan
        if ($p.pricingTier -ne 'Standard' -or $p.subPlan -ne 'P2') { throw 'No se confirmó P2. Ejecuta Inspect y, si abandonas, RestoreFree.' }
        Show-ServerPlan
        Write-Ok 'P2 confirmado; se solicitó agentless scanning. No implica que la VM tenga hallazgos inmediatamente.'
    }
    'Prepare' {
        Require-P2
        Assert-NoOtherServers
        $pub=@(Join-Path $HOME '.ssh/id_ed25519.pub'; Join-Path $HOME '.ssh/id_rsa.pub') | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (-not $pub) { throw 'Falta clave SSH pública. Genera una con ssh-keygen -t ed25519 antes de continuar.' }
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
        if (-not @(Invoke-AzJson vm list -g $Rg | Where-Object name -eq $vmName)) {
            Invoke-Az vm create -g $Rg -n $vmName -l $Location --nics $nic.id --image 'Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest' --size Standard_B2s --storage-sku StandardSSD_LRS --os-disk-name disk-sc500-jit-os --admin-username azureuser --authentication-type ssh --ssh-key-values $pub --security-type TrustedLaunch --enable-secure-boot true --enable-vtpm true -o none
        }
        $target=Get-LabVmAndNic
        $vm=$target.vm
        if ($vm.securityProfile.securityType -ne 'TrustedLaunch' -or -not $vm.securityProfile.uefiSettings.secureBootEnabled -or -not $vm.securityProfile.uefiSettings.vTpmEnabled) { throw 'Trusted Launch, Secure Boot y vTPM no confirmados.' }
        Invoke-Az vm show -g $Rg -n $vmName --query '{VM:name,Security:securityProfile.securityType,SecureBoot:securityProfile.uefiSettings.secureBootEnabled,vTPM:securityProfile.uefiSettings.vTpmEnabled}' -o table
        Write-Ok "VM de práctica privada: $($target.privateIp). No se crea NAT Gateway, Bastion ni IP pública."
    }
    'Probe' { Test-LabFlow '' }
    'ProbeBefore' { Test-LabFlow 'Deny' }
    'ConfigureJit' {
        Require-P2
        $target=Get-LabVmAndNic
        $ep=Get-JitEndpoints
        $p=Get-JitPolicy $ep $target.vm
        if ($p) { Assert-JitPort $p; Write-Ok 'Política JIT existente y limitada; no se sobrescribe.'; break }
        $body=@{kind='Basic';properties=@{virtualMachines=@(@{id=$target.vm.id;ports=@(@{number=22;protocol='TCP';allowedSourceAddressPrefix="$source/32";maxRequestAccessDuration='PT5M'})})}}
        Invoke-RestJsonBody 'put' $ep.get $body
        $p=Get-JitPolicy $ep $target.vm
        if (-not $p) { throw 'Política JIT no visible aún. Repite ConfigureJit tras propagación; no crear otra.' }
        Assert-JitPort $p
        Write-Ok 'JIT configurado solo para TCP/22, origen de documentación /32 y máximo cinco minutos.'
    }
    'RequestJit' {
        Require-P2
        $target=Get-LabVmAndNic
        $ep=Get-JitEndpoints
        $p=Get-JitPolicy $ep $target.vm
        if (-not $p) { throw 'Ejecuta ConfigureJit o la alternativa Portal primero.' }
        Assert-JitPort $p
        Test-LabFlow 'Deny'
        $body=@{virtualMachines=@(@{id=$target.vm.id;ports=@(@{number=22;duration='PT5M';allowedSourceAddressPrefix="$source/32"})});justification='SC-500 Demo 23 - simulacion NSG, cinco minutos'}
        Invoke-RestJsonBody 'post' $ep.init $body
        Write-Info 'Solicitud enviada; ejecuta ProbeDuring enseguida. Si todavía Deny, espera unos segundos y repite la lectura; no solicites otra ventana.'
    }
    'ProbeDuring' { Test-LabFlow 'Allow' }
    'ProbeAfter' { Test-LabFlow 'Deny' }
    'Cleanup' {
        if (Get-LabGroup) {
            $resources=@(Invoke-AzJson resource list -g $Rg)
            foreach ($r in $resources) {
                $allowed=(
                    ($r.type -eq 'Microsoft.Compute/virtualMachines' -and $r.name -eq $vmName) -or
                    ($r.type -eq 'Microsoft.Compute/disks' -and ($r.name -eq 'disk-sc500-jit-os' -or $r.name -like 'vm-sc500-jit_OsDisk*')) -or
                    ($r.type -eq 'Microsoft.Network/networkInterfaces' -and $r.name -eq 'nic-sc500-jit') -or
                    ($r.type -eq 'Microsoft.Network/networkSecurityGroups' -and $r.name -eq 'nsg-sc500-jit') -or
                    ($r.type -eq 'Microsoft.Network/virtualNetworks' -and $r.name -eq 'vnet-sc500-jit') -or
                    ($r.type -eq 'Microsoft.Compute/virtualMachines/extensions' -and $r.id -like "$Scope/providers/Microsoft.Compute/virtualMachines/$vmName/extensions/*") -or
                    ($r.type -eq 'Microsoft.Security/locations/jitNetworkAccessPolicies' -and ($r.name -eq 'default' -or $r.name -like '*/default'))
                )
                if (-not $allowed) { throw "Recurso inesperado en el grupo de demo: $($r.name) ($($r.type)). No borrar." }
            }
            $vms=@(Invoke-AzJson vm list -g $Rg)
            if (@($vms | Where-Object name -ne $vmName).Count) { throw 'Grupo contiene VM ajena. No borrar.' }
            if ($vms.Count -eq 1) {
                $ep=Get-JitEndpoints
                $p=Get-JitPolicy $ep $vms[0]
                if ($p) { Invoke-Az rest --method delete --url $ep.get -o none; Write-Info 'Se retiró únicamente la política JIT de este grupo.' }
            }
            Write-Warn 'Se eliminará el grupo marcado de Demo 23: VM, disco, NIC, NSG y VNet. No se toca Network Watcher compartido.'
            Remove-LabGroup
        } else { Write-Info 'Grupo de Demo 23 no existe.' }
        Write-Warn 'La eliminación puede seguir en curso. Ejecuta RestoreFree para dejar de pagar P2, y después VerifyCleanup.'
    }
    'RestoreFree' {
        $p=Get-Plan
        $j=Get-Journal
        if ($p.pricingTier -eq 'Free') {
            if ($j) { Remove-Item -LiteralPath $stateFile -Force }
            Write-Ok 'Plan ya está Free; no se modifica.'
            break
        }
        if (-not $j) { throw 'No hay registro de que P2 pertenezca a esta práctica. No deshabilitar un plan ajeno; revisa origen y portal.' }
        if ($p.pricingTier -ne 'Standard' -or $p.subPlan -ne 'P2') { throw 'El plan cambió a un estado diferente. No restaurar a ciegas.' }
        Assert-NoOtherServers
        if (Get-LabGroup) { Write-Warn 'Todavía existe el grupo de demo. Restaurar Free no elimina VM/discos; termina Cleanup/VerifyCleanup.' }
        if ((Read-Host 'Confirma que no hay inscripción MDE directa ajena y que quieres restaurar SOLO Defender for Servers a Free. Escribe RESTAURAR-FREE') -cne 'RESTAURAR-FREE') { throw 'Reversión cancelada. P2 aún puede facturar.' }
        Invoke-Az security pricing create -n VirtualMachines --tier free --subscription $SubscriptionId -o none
        if ((Get-Plan).pricingTier -ne 'Free') { throw 'No se confirmó Free. Conserva registro y revisa portal.' }
        Remove-Item -LiteralPath $stateFile -Force
        Write-Ok 'Defender for Servers restaurado a Free; no se cambiaron otros planes.'
    }
    'VerifyCleanup' {
        $p=Get-Plan
        $groupExists=(Invoke-Az group exists -n $Rg -o tsv).Trim() -eq 'true'
        Write-Info "Grupo existe: $groupExists | Plan: $($p.pricingTier) | Registro local: $(Test-Path -LiteralPath $stateFile)"
        if ($groupExists) { throw 'Grupo aún existe. Espera que finalice la eliminación o revisa errores/bloqueos.' }
        if ($p.pricingTier -ne 'Free' -or (Get-Journal)) { throw 'P2/registro no cerrado. Ejecuta RestoreFree y vuelve a verificar.' }
        Write-Ok 'Grupo ausente y plan Free confirmado. Consulta Cost Management para cargos procesados con retraso.'
    }
    default { throw 'Acción no implementada.' }
}
