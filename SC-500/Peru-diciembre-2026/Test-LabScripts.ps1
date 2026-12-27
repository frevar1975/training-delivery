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
foreach($lab in $catalog){
    $path=Join-Path $root $lab.script
    if(-not(Test-Path -LiteralPath $path)){throw "Sin script: $path"}
}
Write-Host "[OK] $($paths.Count) scripts y $($catalog.Count) entradas verificadas. No se probaron permisos ni recursos en Azure." -ForegroundColor Green
