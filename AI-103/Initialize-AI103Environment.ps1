# AI-103 LAB 00: instalar solo requisitos locales faltantes; sin recursos Azure.
[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='Low')]
param([switch]$CheckOnly,[switch]$Connect,[switch]$Strict)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'scripts\AI103.Common.ps1')
$results=New-Object 'System.Collections.Generic.List[object]'
$canInstall=(-not $CheckOnly -and -not $WhatIfPreference)
$windows=($env:OS -eq 'Windows_NT')
function Result([string]$Name,[string]$State,[string]$Message){
    $results.Add([pscustomobject]@{Name=$Name;State=$State})
    $color=if($State -in @('OK','INSTALADO')){'Green'}elseif($State -in @('PLAN','INFO')){'Cyan'}else{'Yellow'}
    Write-Host "[$State] $Name | $Message" -ForegroundColor $color
}
function Ensure-App([string]$Name,[string[]]$Commands,[string]$Package,[string[]]$Probe){
    $path=Get-AI103App $Commands
    if($path){
        $r=Invoke-AI103Native $path $Probe
        if($r.Ok){Result $Name 'OK' (($r.Text -split '\r?\n')[0]);return $path}
    }
    if($CheckOnly -or $WhatIfPreference){Result $Name $(if($WhatIfPreference){'PLAN'}else{'PENDIENTE'}) "winget install --id $Package --exact";return $null}
    $winget=Get-AI103App @('winget.exe','winget')
    if(-not $windows -or -not $winget){Result $Name 'MANUAL' "Instala $Package desde la fuente oficial; WinGet no disponible.";return $null}
    if($PSCmdlet.ShouldProcess($Package,'Instalar con WinGet')){
        $r=Invoke-AI103Native $winget @('install','--id',$Package,'--exact','--source','winget','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
        Update-AI103Path
        $path=Get-AI103App $Commands
        if($r.Ok -and $path -and (Invoke-AI103Native $path $Probe).Ok){Result $Name 'INSTALADO' 'Comprobado';return $path}
        Result $Name 'PENDIENTE' "WinGet codigo $($r.Code). Reabre terminal o instala manualmente."
    }
    return $null
}
function Find-Python313 {
    $py=Get-AI103App @('py.exe','py')
    if($py){
        $r=Invoke-AI103Native $py @('-3.13','-c','import sys; print(sys.executable)')
        if($r.Ok -and (Test-Path -LiteralPath $r.Text.Trim())){return $r.Text.Trim()}
    }
    $python=Get-AI103App @('python.exe','python3','python')
    if($python -and (Invoke-AI103Native $python @('-c','import sys; assert sys.version_info[:2]==(3,13)')).Ok){return $python}
    if($env:LOCALAPPDATA){
        $candidate=Join-Path $env:LOCALAPPDATA 'Programs\Python\Python313\python.exe'
        if(Test-Path -LiteralPath $candidate){if((Invoke-AI103Native $candidate @('-c','import sys; assert sys.version_info[:2]==(3,13)')).Ok){return $candidate}}
    }
    return $null
}
try{
    Update-AI103Path
    $pwsh=Ensure-App 'PowerShell 7' @('pwsh.exe','pwsh') 'Microsoft.PowerShell' @('-NoLogo','-NoProfile','-Command','if ($PSVersionTable.PSVersion.Major -lt 7) {exit 1}; $PSVersionTable.PSVersion.ToString()')
    $git=Ensure-App 'Git' @('git.exe','git') 'Git.Git' @('--version')
    $code=Ensure-App 'VS Code' @('code.cmd','code') 'Microsoft.VisualStudioCode' @('--version')
    $az=Ensure-App 'Azure CLI' @('az.cmd','az') 'Microsoft.AzureCLI' @('--version')
    if($az){
        $v=Invoke-AI103Native $az @('version','-o','json')
        try{
            if(-not $v.Ok){throw 'version'}
            $j=$v.Text|ConvertFrom-Json
            if([version]$j.'azure-cli' -lt [version]'2.80.0'){Result 'Azure CLI minima' 'PENDIENTE' 'Actualiza Azure CLI a 2.80.0 o posterior (az upgrade).'}
            else{Result 'Azure CLI minima' 'OK' '>= 2.80.0'}
        }catch{Result 'Azure CLI minima' 'PENDIENTE' 'No se pudo verificar la version.'}
    }
    $python=Find-Python313
    if(-not $python){
        if($canInstall -and $windows -and ($winget=Get-AI103App @('winget.exe','winget'))){
            if($PSCmdlet.ShouldProcess('Python.Python.3.13','Instalar con WinGet')){
                $r=Invoke-AI103Native $winget @('install','--id','Python.Python.3.13','--exact','--source','winget','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
                Update-AI103Path
                $python=Find-Python313
            }
        }
    }
    if($python){Result 'Python 3.13' 'OK' ((Invoke-AI103Native $python @('--version')).Text)}
    else{Result 'Python 3.13' $(if($WhatIfPreference){'PLAN'}else{'PENDIENTE'}) 'winget install --id Python.Python.3.13 --exact; abre nueva terminal.'}
    # Entorno fuera de Git: no activar ni cambiar politica de ejecucion.
    $venv=Join-Path (Get-AI103LocalRoot) 'venv'
    $venvPython=Join-Path $venv $(if($windows){'Scripts\python.exe'}else{'bin/python'})
    if($python -and -not (Test-Path -LiteralPath $venvPython) -and $canInstall -and $PSCmdlet.ShouldProcess($venv,'Crear entorno virtual AI-103')){
        $null=Invoke-AI103Native $python @('-m','venv',$venv)
    }
    $requirements=Join-Path $PSScriptRoot 'config\requirements.txt'
    $sdkOk=$false
    if(Test-Path -LiteralPath $venvPython){
        $verify='import sys, importlib.metadata as m; from azure.ai.projects import AIProjectClient; from azure.identity import AzureCliCredential; from openai import OpenAI; import dotenv; assert sys.version_info[:2]==(3,13); assert m.version("azure-ai-projects").split(".")[0]=="2"; assert tuple(int(x) for x in m.version("azure-ai-projects").split(".")[:2])>=(2,3); assert 2<=int(m.version("openai").split(".")[0])<4; assert int(m.version("azure-identity").split(".")[0])==1; assert int(m.version("python-dotenv").split(".")[0])==1; print("SDK imports OK")'
        $r=Invoke-AI103Native $venvPython @('-c',$verify)
        if(-not $r.Ok -and $canInstall -and $PSCmdlet.ShouldProcess($venv,'Instalar SDK faltante desde requirements.txt')){
            $null=Invoke-AI103Native $venvPython @('-m','pip','install','-r',$requirements)
            $r=Invoke-AI103Native $venvPython @('-c',$verify)
        }
        $pipCheck=Invoke-AI103Native $venvPython @('-m','pip','check')
        $sdkOk=($r.Ok -and $pipCheck.Ok)
        if($sdkOk -and $canInstall -and $PSCmdlet.ShouldProcess($venv,'Guardar inventario local de versiones')){
            $freeze=Invoke-AI103Native $venvPython @('-m','pip','freeze')
            if($freeze.Ok){$freeze.Text|Set-Content -LiteralPath (Join-Path (Get-AI103LocalRoot) 'requirements-resolved.txt') -Encoding UTF8}
        }
    }
    if($sdkOk){Result 'SDK Azure AI Projects 2.x, Identity, OpenAI, dotenv' 'OK' 'Importaciones y pip check correctos.'}
    else{Result 'SDK / entorno virtual' $(if($WhatIfPreference){'PLAN'}else{'PENDIENTE'}) 'Ejecuta instalador con Python 3.13; verifica red y pip. No se instala en Python global.'}
    if($code){
        $ext=Invoke-AI103Native $code @('--list-extensions')
        foreach($item in @(@{Name='VS Code Python';Id='ms-python.python'},@{Name='Foundry Toolkit';Id='ms-windows-ai-studio.windows-ai-studio'})){
            if($ext.Ok -and (($ext.Text -split '\r?\n') -contains $item.Id)){Result $item.Name 'OK' 'Instalada';continue}
            if($canInstall -and $PSCmdlet.ShouldProcess($item.Id,'Instalar extension desde marketplace')){
                $r=Invoke-AI103Native $code @('--install-extension',$item.Id)
                $after=Invoke-AI103Native $code @('--list-extensions')
                if($r.Ok -and $after.Ok -and (($after.Text -split '\r?\n') -contains $item.Id)){Result $item.Name 'INSTALADO' 'Comprobada';continue}
            }
            Result $item.Name $(if($WhatIfPreference){'PLAN'}else{'PENDIENTE'}) "Instala $($item.Id) en VS Code; recarga la ventana."
        }
    }else{Result 'Extensiones VS Code' 'PENDIENTE' 'VS Code debe estar disponible.'}
    $dotnet=Get-AI103App @('dotnet.exe','dotnet')
    if($dotnet -and (Invoke-AI103Native $dotnet @('--list-runtimes')).Text -match 'Microsoft\.NETCore\.App'){Result '.NET Runtime' 'OK' 'Runtime presente; Toolkit puede pedir version especifica.'}
    else{Result '.NET Runtime' 'MANUAL' 'Foundry Toolkit indica runtime requerido; instala solo la version solicitada desde Microsoft.'}
    $context=Test-AI103AzureContext -Connect:($Connect -and -not $WhatIfPreference -and -not $CheckOnly)
    if($context.Ok){Result 'TENANT AZURE' 'OK' $context.Detail}
    else{Result 'TENANT AZURE' 'PENDIENTE' $context.Detail}
    Result 'Permisos Foundry y cuota regional' 'MANUAL' 'Verifica RBAC, modelo/SKU, cuota, region y presupuesto en Azure. No se crean recursos.'
    $pending=@($results|Where-Object {$_.State -in @('PENDIENTE','MANUAL')}).Count
    Write-Host "`nResumen: $($results.Count) verificaciones; $pending pendientes/manuales. Sin cambios de recursos Azure." -ForegroundColor Cyan
    if($Strict -and $pending){exit 1}
}catch{
    Write-Host "[PENDIENTE] Diagnostico local interrumpido: $($_.Exception.Message). Reintenta tras revisar." -ForegroundColor Yellow
    if($Strict){exit 1}
}
