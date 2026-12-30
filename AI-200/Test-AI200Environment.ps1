# Validacion sin instalar por defecto; compatible PS 5.1/7. Reutiliza el instalador.
# -InstallMissing instala solamente requisitos faltantes, -Connect explicita autenticacion Azure.
[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='Low')]
param(
    [ValidatePattern('^([0-2][0-9])$')][string]$Lab='00',
    [switch]$InstallMissing,
    [switch]$Connect,
    [switch]$Strict
)
$setup=Join-Path $PSScriptRoot 'Setup-AI200Environment.ps1'
if(-not (Test-Path -LiteralPath $setup)){
    Write-Host '[PENDIENTE] Falta Setup-AI200Environment.ps1; sincroniza la rama AI-200.' -ForegroundColor Yellow
    return
}
& $setup -Lab $Lab -CheckOnly:(-not $InstallMissing) -Connect:$Connect -Strict:$Strict -WhatIf:$WhatIfPreference
