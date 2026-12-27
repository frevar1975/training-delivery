# SC-500 Perú · Privileged Identity Management: acceso Just-in-Time
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        $u=Get-LabUser
        $u | Select-Object displayName,userPrincipalName,id
        Invoke-Az rest --method get --url 'https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments' --query "value[?principalId=='$($u.id)'].{Principal:principalId,Role:roleDefinitionId,Scope:directoryScopeId}" -o table
    }
    default { throw 'Acción no implementada' }
}
