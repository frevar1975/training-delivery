# PowerShell 7. Inspecciona los requisitos y contexto; no crea ni modifica recursos.
[CmdletBinding()]
param([ValidatePattern('^([0-2][0-9])$')][string]$Lab='00',[switch]$Connect)
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$catalog=Get-Content -LiteralPath (Join-Path $root 'data/labs.json') -Raw | ConvertFrom-Json
$item=$catalog.labs | Where-Object id -eq $Lab
if($Lab -ne '00' -and -not $item){ throw "Lab $Lab inexistente." }
$local=$Lab -ne '00' -and $item.tenant -eq 'local'
$fail=0
function Check($name,$ok,$detail){
 if($ok){Write-Host "[OK] $name | $detail" -ForegroundColor Green}
 else{Write-Host "[FALTA] $name | $detail" -ForegroundColor Yellow; $script:fail++}
}
function Warn($name,$detail){Write-Host "[REVISAR] $name | $detail" -ForegroundColor Cyan}
function Has($name){[bool](Get-Command $name -ErrorAction SilentlyContinue)}
Check 'PowerShell 7' ($PSVersionTable.PSVersion.Major -ge 7) $PSVersionTable.PSVersion
Check 'Git' (Has 'git') 'git --version'
Check 'VS Code' (Has 'code') 'code --version'
$py=$null
if(Has 'py'){$py= & py -3 --version 2>&1}
elseif(Has 'python'){$py= & python --version 2>&1}
$versionOK=$false
if("$py" -match 'Python (\d+)\.(\d+)'){ $versionOK=([int]$Matches[1] -gt 3 -or ([int]$Matches[1] -eq 3 -and [int]$Matches[2] -ge 12)) }
Check 'Python 3.12+' $versionOK "$py"
if($Lab -eq '00' -or $item.topic -eq 'azure-kubernetes-service'){Check 'kubectl' (Has 'kubectl') 'AKS'}
if($Lab -eq '00' -or $item.topic -eq 'azure-database-postgresql'){Check 'psql' (Has 'psql') 'PostgreSQL'}
if($Lab -in @('00','23','24')){
  Check 'Azure Functions Core Tools' (Has 'func') 'ejecuta func --version; se requiere 4+'
  if(Has 'func'){ $fv= & func --version 2>&1; Check 'Functions Core Tools 4+' ("$fv" -match '^([4-9]|[1-9][0-9]+)\.') "$fv" }
  if(Has 'code'){
    $ext= & code --list-extensions
    if($Lab -in @('00','23')){Check 'GitHub Copilot' ([bool]($ext -match '^github\.copilot(-chat)?$')) 'acceso/licencia por verificar en VS Code'}
    if($Lab -in @('00','24')){Check 'Azurite' ([bool]($ext -match '^azurite\.azurite$')) 'iniciar Blob, Queue y Table antes de func start'}
    Check 'Azure Functions extension' ([bool]($ext -match '^ms-azuretools\.vscode-azurefunctions$')) 'VS Code'
  }
}
if(-not $local){
  if(-not (Has 'az')){Check 'Azure CLI' $false 'instalar Azure CLI'; throw 'Azure CLI requerido.'}
  Check 'Azure CLI' $true 'az version'
  $sc=Join-Path (Split-Path -Parent $root) 'SC-500/Peru-diciembre-2026'
  $reader=Join-Path $sc 'Get-SC500LocalProfile.ps1'
  if(-not (Test-Path -LiteralPath $reader)){throw 'No se encuentra lector SC-500. Sincroniza el repo completo; no se usara un perfil alternativo.'}
  $p=& $reader -Profile azure
  if(-not $p.admin){throw 'Configura la cuenta Azure autorizada en el perfil SC-500 antes de continuar.'}
  if($Connect){ & (Join-Path $sc 'Connect-SC500AzureProfile.ps1') }
  $raw=& az account show -o json 2>$null
  if($LASTEXITCODE -ne 0 -or -not $raw){throw 'Sin sesion Azure CLI. Usa -Connect para autenticar explicitamente con el perfil Azure.'}
  $a=$raw | ConvertFrom-Json
  if($a.state -ne 'Enabled' -or $a.tenantId -ne $p.tenantId -or $a.id -ne $p.subscriptionId -or $a.user.name -ne $p.admin){
    throw 'Contexto Azure distinto al perfil compartido: detente. Repite con -Connect si tienes autorizacion.'
  }
  Check 'Tenant, suscripcion y cuenta' $true 'coinciden con perfil Azure SC-500'
  Write-Host "[INFO] Region de perfil: $($p.location). No implica disponibilidad de servicios."
  if($Lab -eq '00' -or $item.topic -eq 'azure-managed-redis'){
    $raw=& az extension show --name redisenterprise -o json 2>$null
    Check 'Extension redisenterprise' ($LASTEXITCODE -eq 0 -and [bool]$raw) 'revisar version con az extension show; no se instala automaticamente'
  }
  Warn 'Coste, roles, cuotas y SKU' 'Revisarlos en el portal Azure y la guia oficial por lab. Este chequeo no certifica permisos o capacidad.'
  Warn 'Grupo de recursos' 'Usa un RG exclusivo, aprueba el costo y confirma que esta vacio antes de ejecutar azdeploy.py. No reutilices un RG ajeno.'
}else{Write-Host '[NO APLICA] Azure CLI/tenant para esta practica local.'; if($Connect){Warn 'Connect omitido' 'El laboratorio es local.'}}
if($fail -gt 0){throw "$fail requisitos pendientes. No ejecutes el laboratorio hasta resolverlos."}
Write-Host '[OK] Herramientas y contexto basicos. Despliegue aun no validado.' -ForegroundColor Green
