# Descarga y extrae SOLO el starter de una revision oficial; no ejecuta codigo ni despliega Azure.
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][ValidatePattern('^(0[1-9]|1[0-9]|2[0-9])$')][string]$Lab,
      [string]$Destination=(Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'AI-200-labs'))
$ErrorActionPreference='Stop'
$catalog=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'data/labs.json') -Raw | ConvertFrom-Json
$entry=$catalog.labs | Where-Object id -eq $Lab
if(-not $entry){throw 'Lab inexistente.'}
if(-not $entry.zip){Write-Host 'Lab sin ZIP: crea el proyecto MCP siguiendo la guia oficial.';return}
if(-not (Get-Command git -ErrorAction SilentlyContinue)){throw 'Git es necesario para verificar el Git blob SHA del paquete.'}
$dest=Join-Path $Destination ("demo-"+$Lab)
if(Test-Path -LiteralPath $dest){throw "El destino ya existe: $dest. Usa otro destino para no sobrescribir trabajo."}
if(-not $PSCmdlet.ShouldProcess($dest,"Descargar ZIP oficial anclado a $($catalog.revision) y extraer")){return}
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
$tmp=Join-Path $Destination (".ai200-"+[guid]::NewGuid().ToString('N')+".zip")
$staging=Join-Path $Destination (".ai200-"+[guid]::NewGuid().ToString('N'))
try{
 Invoke-WebRequest -Uri $entry.zip.url -OutFile $tmp
 if((Get-Item -LiteralPath $tmp).Length -ne $entry.zip.size){throw 'Longitud inesperada. No se extrae.'}
 $sha=(& git hash-object -- $tmp).Trim()
 if($LASTEXITCODE -ne 0 -or $sha -ne $entry.zip.sha){throw 'SHA Git no coincide. No se extrae.'}
 # Expand-Archive de PowerShell moderno verifica el destino de las entradas.
 Expand-Archive -LiteralPath $tmp -DestinationPath $staging
 if(Test-Path -LiteralPath $dest){throw 'El destino se creo mientras se descargaba. No se sobrescribe.'}
 Move-Item -LiteralPath $staging -Destination $dest
 Write-Host "[OK] Paquete original verificado: $dest"
 Write-Host "Abre la carpeta y sigue la guia en el portal. No se ejecuto azdeploy.py."
}finally{
 if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp -Force}
 if(Test-Path -LiteralPath $staging){Remove-Item -LiteralPath $staging -Recurse -Force}
}
