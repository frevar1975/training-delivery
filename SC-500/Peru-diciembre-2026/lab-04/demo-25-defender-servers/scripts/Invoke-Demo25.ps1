# SC-500 · PPT 07 · Defender for Servers: inspección de solo lectura.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az security pricing show -n VirtualMachines --query '{Plan:pricingTier,Subplan:subPlan,Extensions:extensions}' -o json
        Write-Info 'Plan de suscripción: Free/Standard y P1/P2. La configuración no prueba cobertura individual ni resultados. No se habilita ningún plan.'
    }
    'Validate' {
        # Solo mostrar evaluaciones de la VM dedicada de Demo 23, si existe.
        $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes("$TenantId/$SubscriptionId/23"))).Substring(0,8).ToLowerInvariant()
        $serverRg="rg-sc500-pe-23-$hash"
        if ((Invoke-Az group exists -n $serverRg -o tsv).Trim() -ne 'true') { Write-Warn 'No existe VM de Demo 23; revisa inventario autorizado en el portal o usa ejercicio conceptual.'; break }
        $group=Invoke-AzJson group show -n $serverRg
        if (-not $group.tags -or -not $group.tags.PSObject.Properties['SC500Lab'] -or $group.tags.SC500Lab -ne "PE-23-$hash") { throw 'Grupo no marcado para Demo 23.' }
        $vm=@(Invoke-AzJson vm list -g $serverRg | Where-Object name -eq 'vm-sc500-jit')
        if ($vm.Count -ne 1) { Write-Warn 'VM de demo no encontrada; no hay evidencia individual.'; break }
        $id=$vm[0].id
        $results=@(Invoke-AzJson security assessment list --query '[].{Recommendation:displayName,Status:status.code,Assessment:id}' | Where-Object { $_.Assessment -like "$id/providers/Microsoft.Security/assessments/*" })
        if ($results.Count -eq 0) { Write-Warn 'No hay evaluaciones devueltas para la VM. Comprueba cobertura, tiempo de ingestión y permisos; no equivale a cero vulnerabilidades.'; break }
        $results | Format-Table Recommendation,Status -AutoSize
        Write-Info 'Consulta las recomendaciones y evidencias individuales en Defender for Cloud; no se ejecuta remediación ni se cambia la configuración.'
    }
    default { throw 'Acción no implementada.' }
}
