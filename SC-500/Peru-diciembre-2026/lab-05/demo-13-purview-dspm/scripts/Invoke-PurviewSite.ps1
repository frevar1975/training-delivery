#requires -Version 7.0
[CmdletBinding()]param(
  [Parameter(Mandatory)][uri]$SiteUrl,
  [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9.-]+\.sharepoint\.com$')][string]$ExpectedMctHost,
  [Parameter(Mandatory)][guid]$ClientId,
  [ValidateSet('Inspect','Seed','Validate')][string]$Action='Inspect',
  [switch]$Apply
)
$ErrorActionPreference='Stop'
if ($SiteUrl.Scheme -ne 'https' -or $SiteUrl.Host -notlike '*.sharepoint.com' -or $SiteUrl.AbsolutePath.TrimEnd('/') -ine '/sites/SC500-AI-DataStore-PE' -or $SiteUrl.Query -or $SiteUrl.Fragment -or $SiteUrl.UserInfo) {
  throw 'Indica la URL HTTPS exacta del sitio dedicado /sites/SC500-AI-DataStore-PE; no se admiten sitios ajenos.'
}
if ($SiteUrl.Host -ine $ExpectedMctHost) { throw 'La URL no corresponde al host SharePoint verificado del NUEVO tenant MCT. No uses el sitio del tenant anterior.' }
Write-Host "[INFO] Perfil MCT: el host coincide. Comprueba la cuenta MCT en el selector interactivo; no uses otra cuenta." -ForegroundColor Cyan
if (-not (Get-Module -ListAvailable PnP.PowerShell)) { throw 'PnP.PowerShell no está instalado. Usa el portal o instala la versión compatible autorizada.' }
Import-Module PnP.PowerShell -ErrorAction Stop
$conn=Connect-PnPOnline -Url $SiteUrl.AbsoluteUri -ClientId $ClientId.ToString() -Interactive -ReturnConnection
$web=Get-PnPWeb -Includes Url,Title -Connection $conn
if ($web.Url.TrimEnd('/') -ine $SiteUrl.AbsoluteUri.TrimEnd('/') -or $web.Title -ine 'SC500 AI Data Store PE') { throw 'URL o título del sitio no corresponden al sitio dedicado de la demo.' }
Write-Host "[OK] Sitio verificado: $($web.Url)" -ForegroundColor Green
$library='Shared Documents'
$files=@(Get-PnPFolderItem -FolderSiteRelativeUrl $library -ItemType File -Connection $conn)
if($Action -eq 'Seed'){
  if (-not $Apply -or (Read-Host 'Escribe SC500-SEED para cargar documentos ficticios sin sobrescribir') -cne 'SC500-SEED'){throw 'Carga cancelada.'}
  $data=Join-Path $PSScriptRoot '../../../data/lab-13'
  foreach($file in (Get-ChildItem -LiteralPath $data -File -Filter '*.txt')){
    if($files.Name -contains $file.Name){Write-Host "[INFO] Ya existe $($file.Name); no se reemplaza.";continue}
    Add-PnPFile -Path $file.FullName -Folder $library -Connection $conn|Out-Null
  }
}
Get-PnPFolderItem -FolderSiteRelativeUrl $library -ItemType File -Connection $conn | Select-Object Name,TimeLastModified
Write-Host '[INFO] Verifica permisos del grupo limitado y etiquetas en el portal. Este script no otorga permisos ni modifica licencias.'
