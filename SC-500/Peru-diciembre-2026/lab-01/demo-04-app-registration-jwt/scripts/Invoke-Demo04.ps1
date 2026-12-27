# SC-500 Perú · App Registration y JWT
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az ad app list --display-name sc500-demo04-jwt --query '[].{Name:displayName,AppId:appId,Audience:signInAudience}' -o table
    }
    default { throw 'Acción no implementada' }
}
