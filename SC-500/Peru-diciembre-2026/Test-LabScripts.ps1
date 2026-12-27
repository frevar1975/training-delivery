#requires -Version 7.0
# Validación sintáctica local; no ejecuta comandos ni se conecta a Azure.
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$paths=@(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.ps1' | Where-Object {$_.FullName -notmatch '[\\/]\.venv[\\/]'})
$failures=@()
foreach($file in $paths){
    $tokens=$null;$parseErrors=$null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
    if($parseErrors){
        $failures+=@($parseErrors | ForEach-Object{"$($file.Name):$($_.Extent.StartLineNumber): $($_.Message)"})
    } else { Write-Host "[OK] $($file.FullName)" -ForegroundColor Green }
}
if($failures){$failures|Write-Host;throw 'Hay errores de sintaxis.'}
$catalog=Get-Content (Join-Path $root 'scripts/catalog.json') -Raw|ConvertFrom-Json
if (@($catalog | Where-Object environment -eq 'azure').Count -ne 16 -or @($catalog | Where-Object environment -eq 'mct').Count -ne 6 -or $catalog.Count -ne 22) { throw 'Matriz Azure/MCT no coincide (16 Azure, 6 MCT).' }
foreach($lab in $catalog){
    $html = Get-Content -LiteralPath (Join-Path $root "$($lab.path)/index.html") -Raw
    if ($html -notmatch ('data-environment="' + $lab.environment + '"')) { throw "Perfil inconsistente en Demo $($lab.id)" }
    if ($html -notmatch 'data-active-context') { throw "Falta contexto visible en Demo $($lab.id)" }
    $path=Join-Path $root $lab.script
    if(-not(Test-Path -LiteralPath $path)){throw "Sin script: $path"}
}
Write-Host "[OK] $($paths.Count) scripts y $($catalog.Count) entradas verificadas. No se probaron permisos ni recursos en Azure." -ForegroundColor Green
