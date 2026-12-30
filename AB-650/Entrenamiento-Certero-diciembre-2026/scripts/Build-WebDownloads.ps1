#Requires -Version 5.1
<#
.SYNOPSIS
Regenera los archivos .ps1 que el visor descarga directamente, incluso con file:.
.DESCRIPTION
Ejecutar desde cualquier carpeta después de modificar un .ps1 enlazado desde
index.html, y confirmar el cambio de lab-download.js junto con el script fuente.
-Check valida que los bytes incorporados coincidan sin escribir archivos.
#>
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$course = Split-Path -Parent $PSScriptRoot
$helper = Join-Path $course 'lab-download.js'
$paths = @((Join-Path $course 'index.html'))
$paths += Get-ChildItem -LiteralPath $course -Directory -Filter 'lab-*' |
    ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -Directory -Filter 'demo-*' } |
    ForEach-Object { Join-Path $_.FullName 'index.html' } |
    Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
if ($paths.Count -ne 35) { throw "Se requiere la copia completa del curso (indice y 34 demos)." }
$examRoot = Join-Path $course "exam"
if (Test-Path -LiteralPath $examRoot -PathType Container) {
    $paths += @(Get-ChildItem -LiteralPath $examRoot -Directory -Filter "case-*" | ForEach-Object { Join-Path $_.FullName "index.html" } | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })
}
$files = @{}
foreach ($page in $paths) {
    $html = [IO.File]::ReadAllText($page)
    foreach ($match in [regex]::Matches($html, '<a\b[^>]*\bhref="([^"]+\.ps1)"', 'IgnoreCase')) {
        $relative = $match.Groups[1].Value
        if ($relative -notmatch '^(?:\.\./|\./|scripts/|Test-DemoRequisitos\.ps1$)') { continue }
        $full = [IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $page) $relative))
        $rootPrefix = $course.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
        if (!$full.StartsWith($rootPrefix,[StringComparison]::OrdinalIgnoreCase)) { throw "Ruta fuera del curso: $full" }
        if (!(Test-Path -LiteralPath $full -PathType Leaf)) { throw "Falta el script enlazado: $full" }
        $name = [IO.Path]::GetFileName($full)
        if ($files.ContainsKey($name) -and $files[$name] -ne $full) { throw "Nombre de descarga duplicado: $name" }
        $files[$name] = $full
    }
}
$ordered = [ordered]@{}
foreach ($name in ($files.Keys | Sort-Object)) {
    $ordered[$name] = [Convert]::ToBase64String([IO.File]::ReadAllBytes($files[$name]))
}
$json = ConvertTo-Json -InputObject $ordered -Compress
$source = [IO.File]::ReadAllText($helper)
$pattern = '(?s)/\* BEGIN AB650 WEB FILES \*/\s*const webFiles = (.*?);\s*/\* END AB650 WEB FILES \*/'
$region = [regex]::Match($source,$pattern)
if (!$region.Success) { throw 'No existe el bloque de descargas web.' }
$existing = ConvertFrom-Json $region.Groups[1].Value
$properties = @($existing.PSObject.Properties)
$upToDate = $properties.Count -eq $ordered.Count
foreach ($name in $ordered.Keys) {
    $property = $existing.PSObject.Properties[$name]
    if (!$property -or $property.Value -cne $ordered[$name]) { $upToDate = $false }
}
if ($Check) {
    if (!$upToDate) { throw 'Los archivos de descarga estan desactualizados. Ejecuta Build-WebDownloads.ps1.' }
    Write-Host "[OK] $($ordered.Count) archivos de descarga coinciden." -ForegroundColor Green
    return
}
if ($upToDate) {
    Write-Host "[OK] $($ordered.Count) archivos ya actualizados." -ForegroundColor Green
    return
}
$replacement = "/* BEGIN AB650 WEB FILES */`nconst webFiles = $json;`n/* END AB650 WEB FILES */"
$updated = $source.Substring(0,$region.Index) + $replacement + $source.Substring($region.Index+$region.Length)
[IO.File]::WriteAllText($helper,$updated,(New-Object System.Text.UTF8Encoding($false)))
Write-Host "[OK] $($ordered.Count) archivos incorporados en lab-download.js." -ForegroundColor Green
