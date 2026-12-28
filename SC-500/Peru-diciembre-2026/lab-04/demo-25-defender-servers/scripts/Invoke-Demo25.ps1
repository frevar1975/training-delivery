# SC-500 · PPT 07 · Defender for Servers: inspección de solo lectura de la VM Demo 23.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
function Get-Demo23VM {
    $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes("$TenantId/$SubscriptionId/23"))).Substring(0,8).ToLowerInvariant()
    $serverRg="rg-sc500-pe-23-$hash"
    if ((Invoke-Az group exists -n $serverRg -o tsv).Trim() -ne 'true') { throw 'No existe grupo de Demo 23. Primero prepara esa VM; nunca uses servidores ajenos.' }
    $group=Invoke-AzJson group show -n $serverRg
    if (-not $group.tags -or -not $group.tags.PSObject.Properties['SC500Lab'] -or $group.tags.SC500Lab -ne "PE-23-$hash") { throw 'Grupo no marcado para Demo 23.' }
    $vm=@(Invoke-AzJson vm list -g $serverRg | Where-Object name -eq 'vm-sc500-jit')
    if ($vm.Count -ne 1) { throw 'VM de Demo 23 no encontrada; no hay evidencia individual.' }
    $vm[0]
}
switch ($Action) {
    'Inspect' {
        $p=Invoke-AzJson security pricing show -n VirtualMachines
        Invoke-Az security pricing show -n VirtualMachines --query '{Plan:pricingTier,Subplan:subPlan,Extensions:extensions}' -o json
        if ($p.pricingTier -ne 'Standard' -or $p.subPlan -ne 'P2') { Write-Warn 'P2 no confirmado. Vuelve al Demo 23 si quieres cubrir la práctica; no activar otro plan desde aquí.' }
        Write-Info 'Plan habilitado no equivale a cobertura, escaneo ni hallazgos. No se crea una segunda VM.'
    }
    'VerifyCoverage' {
        $vm=Get-Demo23VM
        $url="https://management.azure.com$($vm.id)/providers/Microsoft.Security/pricings/VirtualMachines?api-version=2024-01-01"
        $p=Invoke-AzJson rest --method get --url $url
        Invoke-Az rest --method get --url $url --query '{Tier:properties.pricingTier,Plan:properties.subPlan,Inherited:properties.inherited,InheritedFrom:properties.inheritedFrom,Extensions:properties.extensions}' -o json
        if ($p.properties.pricingTier -ne 'Standard' -or -not $p.properties.PSObject.Properties['subPlan'] -or $p.properties.subPlan -ne 'P2') { throw 'P2 no confirmado para la VM individual. Revisa si hay una exclusión, permisos o latencia de aprovisionamiento.' }
        Write-Ok 'Configuración de precio efectiva Standard/P2 para esta VM; confirmar sensor, agentless e inventario en portal.'
    }
    'Validate' {
        $vm=Get-Demo23VM
        $id=$vm.id
        $results=@(Invoke-AzJson security assessment list --query '[].{Recommendation:displayName,Status:status.code,Assessment:id}' | Where-Object { $_.Assessment -like "$id/providers/Microsoft.Security/assessments/*" })
        if ($results.Count -eq 0) { Write-Warn 'Sin evaluaciones devueltas para esta VM. Agentless tiene cadencia diaria y puede tardar hasta el siguiente ciclo; no equivale a cero vulnerabilidades.'; break }
        $results | Format-Table Recommendation,Status -AutoSize
        Write-Info 'Consulta recomendaciones e inventario real en Defender for Cloud. No se instala malware, se fuerza una alerta ni se remedia desde el script.'
    }
    default { throw 'Acción no implementada.' }
}
