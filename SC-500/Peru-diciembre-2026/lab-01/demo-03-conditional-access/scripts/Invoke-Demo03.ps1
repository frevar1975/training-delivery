# SC-500 Perú · Conditional Access y What If
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az rest --method get --url 'https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies' --query 'value[].{Name:displayName,State:state,Id:id}' -o table
    }
    'Validate' {
        Invoke-Az rest --method get --url 'https://graph.microsoft.com/v1.0/auditLogs/signIns?$top=10' --query 'value[].{Time:createdDateTime,App:appDisplayName,Policies:appliedConditionalAccessPolicies}' -o json
    }
    default { throw 'Acción no implementada' }
}
