#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('All','Core','Graph','Exchange','Teams','SharePoint')]
    [string[]]$Profile = @('All'),
    [switch]$Import
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$requirementsPath = Join-Path $root 'requirements.psd1'
if (-not (Test-Path -LiteralPath $requirementsPath)) {
    throw "No se encontro el manifiesto: $requirementsPath"
}
$requirements = Import-PowerShellDataFile -Path $requirementsPath
$selectedProfiles = @($Profile) + @('Core')
$checkAll = $selectedProfiles -contains 'All'
$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param([string]$Type,[string]$Name,[string]$Required,[string]$Detected,[string]$Status,[string]$Detail)
    $results.Add([pscustomobject]@{
        Tipo = $Type; Requisito = $Name; Minimo = $Required
        Detectado = $Detected; Estado = $Status; Detalle = $Detail
    })
}

$minimumPowerShell = [version]$requirements.PowerShell.Minimum
$powerShellStatus = if ($PSVersionTable.PSVersion -ge $minimumPowerShell) { 'OK' } else { 'ERROR' }
$editionDetail = "Edicion=$($PSVersionTable.PSEdition)"
Add-Result 'Motor' 'PowerShell' $minimumPowerShell $PSVersionTable.PSVersion $powerShellStatus $editionDetail

$architecture = if ([Environment]::Is64BitProcess) { 'x64' } else { 'x86' }
$architectureStatus = if ($architecture -eq $requirements.PowerShell.Architecture) { 'OK' } else { 'ERROR' }
Add-Result 'Motor' 'Arquitectura del proceso' $requirements.PowerShell.Architecture $architecture $architectureStatus 'Usa powershell.exe de 64 bits.'

if ($PSVersionTable.PSEdition -eq 'Desktop') {
    $dotNetKey = 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full'
    $release = $null
    try { $release = (Get-ItemProperty -LiteralPath $dotNetKey -Name Release -ErrorAction Stop).Release } catch { }
    $dotNetStatus = if ($release -and $release -ge $requirements.PowerShell.DotNetFrameworkReleaseMinimum) { 'OK' } else { 'ERROR' }
    $detectedRelease = if ($release) { [string]$release } else { '-' }
    Add-Result 'Motor' '.NET Framework' $requirements.PowerShell.DotNetFrameworkMinimum $detectedRelease $dotNetStatus 'Release de registro; 461808 corresponde a .NET Framework 4.7.2 en Windows 10.'
}

$executionPolicy = Get-ExecutionPolicy
$policyStatus = if ($executionPolicy -in @('Restricted','AllSigned')) { 'ERROR' } else { 'OK' }
Add-Result 'Motor' 'ExecutionPolicy' 'RemoteSigned o menos restrictiva' $executionPolicy $policyStatus 'El instalador no modifica la politica automaticamente.'

foreach ($moduleName in ($requirements.Modules.Keys | Sort-Object)) {
    $rule = $requirements.Modules[$moduleName]
    $applies = $checkAll
    foreach ($item in @($rule.Profiles)) {
        if ($selectedProfiles -contains $item) { $applies = $true }
    }
    if (-not $applies) { continue }

    $available = @(Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending)
    if ($available.Count -eq 0) {
        Add-Result 'Modulo' $moduleName $rule.Minimum '-' 'ERROR' 'No instalado'
        continue
    }

    $best = $available[0]
    $status = if ($best.Version -ge [version]$rule.Minimum) { 'OK' } else { 'ERROR' }
    $detail = "Ruta=$($best.Path)"
    if ($available.Count -gt 1) {
        $versions = @($available | Select-Object -ExpandProperty Version -Unique) -join ', '
        $detail = "Varias versiones: $versions. $detail"
    }

    if ($Import -and $status -eq 'OK') {
        try {
            Import-Module $moduleName -MinimumVersion $rule.Minimum -Force -ErrorAction Stop
            $commandCheck = switch ($moduleName) {
                'ExchangeOnlineManagement' { 'Connect-ExchangeOnline' }
                'Microsoft.Graph.Authentication' { 'Connect-MgGraph' }
                'MicrosoftTeams' { 'Connect-MicrosoftTeams' }
                'Microsoft.Online.SharePoint.PowerShell' { 'Connect-SPOService' }
                'PowerShellGet' { 'Install-Module' }
                default { $null }
            }
            if ($commandCheck) {
                $null = Get-Command $commandCheck -ErrorAction Stop
                $detail = "$detail; importacion y comando $commandCheck correctos"
            } else {
                $detail = "$detail; importacion correcta"
            }
        } catch {
            $status = 'ERROR'
            $detail = "Instalado, pero no se puede importar: $($_.Exception.Message)"
        }
    }
    Add-Result 'Modulo' $moduleName $rule.Minimum $best.Version $status $detail
}

if ($checkAll -or $selectedProfiles -contains 'Graph') {
    $graphVersions = @($results |
        Where-Object { $_.Tipo -eq 'Modulo' -and $_.Requisito -like 'Microsoft.Graph.*' -and $_.Detectado -ne '-' } |
        Select-Object -ExpandProperty Detectado -Unique)
    if ($graphVersions.Count -gt 1) {
        Add-Result 'Compatibilidad' 'Familia Microsoft.Graph' 'misma version' ($graphVersions -join ', ') 'ERROR' 'Alinea todos los modulos Microsoft.Graph para evitar conflictos de ensamblados.'
    }
}

$results | Format-Table Tipo,Requisito,Minimo,Detectado,Estado -AutoSize
$errors = @($results | Where-Object Estado -eq 'ERROR')
if ($errors.Count -gt 0) {
    Write-Host "`n[ERROR] Hay $($errors.Count) requisito(s) pendiente(s)." -ForegroundColor Red
    $errors | Format-List Requisito,Minimo,Detectado,Detalle
    exit 1
}
Write-Host "`n[OK] El perfil solicitado cumple los requisitos." -ForegroundColor Green
exit 0
