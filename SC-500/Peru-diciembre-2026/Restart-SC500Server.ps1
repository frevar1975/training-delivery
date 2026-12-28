# Compatible con Windows PowerShell 5.1 y PowerShell 7.
# Reinicia solo un proceso Python identificado como el servidor de ESTA carpeta.
[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference='Stop'
$expectedScript = (Join-Path $PSScriptRoot 'scripts\Serve-SC500.py')
$expectedScript = [IO.Path]::GetFullPath($expectedScript)
$port = 8500
$listeners = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
$processIds = @($listeners | Select-Object -ExpandProperty OwningProcess -Unique)
if ($processIds.Count) {
    foreach ($processId in $processIds) {
        $process = Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction Stop
        $exactPath = '(?i)(?:^|\s|")' + [regex]::Escape($expectedScript) + '(?=$|\s|")'
        if (-not $process -or $process.Name -notmatch '^(pythonw?|py)(\d+(\.\d+)?)?\.exe$' -or
            -not $process.CommandLine -or $process.CommandLine -notmatch $exactPath) {
            throw "Puerto $port ocupado por PID $processId, que no pude verificar como el servidor de esta carpeta. No se detuvo nada. Cierra manualmente la consola del servidor SC-500 anterior y vuelve a ejecutar."
        }
    }
    foreach ($processId in $processIds) {
        if ($PSCmdlet.ShouldProcess("PID $processId (Serve-SC500.py)",'Detener servidor local anterior')) {
            Stop-Process -Id $processId -ErrorAction Stop
            Write-Host "[OK] Servidor anterior detenido: PID $processId" -ForegroundColor Green
        } else { return }
    }
    for ($i=0;$i -lt 20;$i++) {
        if (-not @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue).Count) { break }
        Start-Sleep -Milliseconds 250
    }
    if (@(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue).Count) {
        throw 'El puerto sigue ocupado. No se detendrá ningún otro proceso.'
    }
}
if ($PSCmdlet.ShouldProcess('Start-SC500.cmd','Iniciar servidor local actualizado')) {
    Write-Host '[INFO] Iniciando el servidor actualizado. Mantén abierta esta consola.' -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot 'Start-SC500.cmd')
    if ($LASTEXITCODE -ne 0) { throw "El servidor terminó con código $LASTEXITCODE. Revisa los mensajes anteriores." }
}
