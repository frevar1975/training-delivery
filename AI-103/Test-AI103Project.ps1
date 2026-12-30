# LAB 01: comprobacion de solo lectura. No despliega modelos ni modifica recursos.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9_.()-]{1,90}$')][string]$ResourceGroup,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]{2,64}$')][string]$FoundryResource,
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9-]{1,64}$')][string]$ProjectName
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'scripts\AI103.Common.ps1')
$c=Test-AI103AzureContext
if(-not $c.Ok){Write-Host "[PENDIENTE] $($c.Detail)" -ForegroundColor Yellow;return}
$az=$c.Az
$sub=[string]$c.Profile.subscriptionId
try{
    $parent=Invoke-AI103Native $az @('cognitiveservices','account','show','--resource-group',$ResourceGroup,'--name',$FoundryResource,'--subscription',$sub,'--only-show-errors','-o','json')
    if(-not $parent.Ok){throw 'Recurso Foundry no accesible. Verifica nombre, grupo, permisos y suscripcion.'}
    $resource=$parent.Text|ConvertFrom-Json
    if($resource.kind -ne 'AIServices'){throw 'El recurso no tiene kind AIServices; comprueba Foundry nuevo.'}
    $p=Invoke-AI103Native $az @('cognitiveservices','account','project','show','--name',$FoundryResource,'--resource-group',$ResourceGroup,'--project-name',$ProjectName,'--subscription',$sub,'-o','json','--only-show-errors')
    if(-not $p.Ok){throw 'No se puede consultar el proyecto. Verifica Azure CLI >=2.80, nombres y permisos.'}
    $project=$p.Text|ConvertFrom-Json
    $endpoint=$project.properties.endpoints.'AI Foundry API'
    if($project.properties.provisioningState -ne 'Succeeded'){throw 'Proyecto aun no aprovisionado correctamente.'}
    if($endpoint -notmatch '^https://[a-zA-Z0-9.-]+\.services\.ai\.azure\.com/api/projects/[a-zA-Z0-9-]+/?$'){throw 'Endpoint de proyecto Foundry nuevo no reconocido; consulta portal y documentacion oficial. No usar claves.'}
    Write-Host '[OK] Cuenta, tenant, suscripcion y proyecto coinciden.' -ForegroundColor Green
    Write-Host "[OK] Foundry nuevo | Region: $($resource.location) | Estado: Succeeded" -ForegroundColor Green
    Write-Host 'Endpoint privado (no pegar en Git ni en evidencia publica):'
    Write-Host $endpoint
    Write-Host '[INFO] Verificacion de plano de administracion. No prueba inferencia, acceso a modelos, cuota ni permisos de plano de datos.'
}catch{Write-Host "[PENDIENTE] $($_.Exception.Message)" -ForegroundColor Yellow}
