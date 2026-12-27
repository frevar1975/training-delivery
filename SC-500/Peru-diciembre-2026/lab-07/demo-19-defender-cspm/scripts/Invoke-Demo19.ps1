# SC-500 Perú · Defender CSPM: postura, cumplimiento y rutas de ataque
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        Invoke-Az security pricing list --query '[].{Plan:name,Tier:pricingTier}' -o table
        Invoke-Az security assessment list --query '[].{Name:name,Display:displayName,Status:status.code}' -o table
    }
    default { throw 'Acción no implementada' }
}
