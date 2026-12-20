#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='Medium')]
param(
    [ValidateSet('Graph','Exchange','Teams','SharePoint')]
    [string[]]$Profile,
    [switch]$UseMinimumVersion
)

$ErrorActionPreference = 'Stop'
if (-not $Profile -or $Profile.Count -eq 0) {
    throw 'Indica al menos un perfil: Graph, Exchange, Teams o SharePoint.'
}
$root = Split-Path -Parent $PSScriptRoot
$requirements = Import-PowerShellDataFile -Path (Join-Path $root 'requirements.psd1')

if (-not (Get-Command Install-Module -ErrorAction SilentlyContinue)) {
    throw 'Install-Module no esta disponible. Repara primero PowerShellGet en una sesion limpia; consulta el README del curso.'
}

foreach ($moduleName in ($requirements.Modules.Keys | Sort-Object)) {
    $rule = $requirements.Modules[$moduleName]
    if ($moduleName -in @('PackageManagement','PowerShellGet')) { continue }
    $applies = $false
    foreach ($item in @($rule.Profiles)) {
        if ($Profile -contains $item) { $applies = $true }
    }
    if (-not $applies) { continue }

    $installed = @(Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending | Select-Object -First 1)
    if ($installed.Count -gt 0 -and $installed[0].Version -ge [version]$rule.Minimum) {
        Write-Host "[OK] $moduleName $($installed[0].Version)" -ForegroundColor Green
        continue
    }

    $parameters = @{
        Name = $moduleName; Scope = 'CurrentUser'; Repository = 'PSGallery'
        Force = $true; AllowClobber = $true; ErrorAction = 'Stop'
    }
    if (-not $UseMinimumVersion -and $rule.Tested) {
        $parameters.RequiredVersion = $rule.Tested
        $target = $rule.Tested
    } else {
        $parameters.MinimumVersion = $rule.Minimum
        $target = "minimo $($rule.Minimum)"
    }
    if ($PSCmdlet.ShouldProcess("$moduleName ($target)", 'Instalar para CurrentUser')) {
        Install-Module @parameters
        Write-Host "[OK] Instalado $moduleName ($target)." -ForegroundColor Green
    }
}

Write-Host "`nAbre una nueva ventana con powershell.exe -NoProfile y ejecuta Test-Requisitos.ps1 -Import." -ForegroundColor Cyan
