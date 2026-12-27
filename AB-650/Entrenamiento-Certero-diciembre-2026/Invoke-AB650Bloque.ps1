#Requires -Version 5.1
# Dot-source this file from the live lab console. No clipboard needed.
# The viewer only saves text; this local helper displays it and requests explicit consent.
$ab650PendingPath = Join-Path $env:LOCALAPPDATA 'AB650\Bloque-pendiente.txt'
if (-not (Test-Path -LiteralPath $ab650PendingPath -PathType Leaf)) {
    Write-Warning 'No hay bloque pendiente. En el visor pulsa Preparar sin portapapeles.'
    return
}
$ab650PendingText = [IO.File]::ReadAllText($ab650PendingPath)
if ([string]::IsNullOrWhiteSpace($ab650PendingText)) {
    Write-Warning 'El bloque esta vacio.'
    return
}
try {
    $ab650PendingScript = [scriptblock]::Create($ab650PendingText)
} catch {
    Write-Warning ('El bloque no es PowerShell valido: ' + $_.Exception.Message)
    return
}
Write-Host '======= BLOQUE PENDIENTE (REVISA TENANT, CUENTA Y ACCIONES) =======' -ForegroundColor Cyan
Write-Host $ab650PendingText
Write-Host '================================================================' -ForegroundColor Cyan
if ((Read-Host 'Escribe EJECUTAR para ejecutar exactamente este bloque, o Enter para cancelar') -cne 'EJECUTAR') {
    Write-Host 'Cancelado. No se ejecuto nada.'
    return
}
# Clear only the reviewed file if no other block has replaced it.
if ((Test-Path -LiteralPath $ab650PendingPath) -and
    ([IO.File]::ReadAllText($ab650PendingPath) -ceq $ab650PendingText)) {
    Remove-Item -LiteralPath $ab650PendingPath -ErrorAction Stop
} else {
    Write-Warning 'El bloque cambio durante la revision. Vuelve a preparar y revisar.'
    return
}
# Dot-sourcing preserves variables and connections in the current lab session.
. $ab650PendingScript
