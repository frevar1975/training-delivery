# SC-500 Perú · Azure RBAC y mínimo privilegio
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        Ensure-LabGroup
        $u = Get-LabUser
        Ensure-Role $u.id User Reader $Scope
        Invoke-Az role assignment list --assignee $u.id --scope $Scope --include-inherited --include-groups --all -o table
    }
    'TestReader' {
        Require-LabGroup
        if (-not $TestUser -or (Invoke-AzJson account show).user.name -ne $TestUser) { throw 'Ejecuta este paso como el usuario de prueba.' }
        Invoke-Az resource list -g $Rg -o table
        Test-ExpectedAzError @('group','update','-n',$Rg,'--set','tags.SC500Demo=ReaderTest','-o','none') 'AuthorizationFailed'
    }
    'Remediate' {
        Require-LabGroup
        $u = Get-LabUser
        Ensure-Role $u.id User Contributor $Scope
        Remove-ExactRole $u.id Reader $Scope
    }
    'Validate' {
        Require-LabGroup
        if (-not $TestUser -or (Invoke-AzJson account show).user.name -ne $TestUser) { throw 'Ejecuta este paso como el usuario de prueba.' }
        Invoke-Az group update -n $Rg --set tags.SC500Demo=ContributorTest --query tags -o json
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
