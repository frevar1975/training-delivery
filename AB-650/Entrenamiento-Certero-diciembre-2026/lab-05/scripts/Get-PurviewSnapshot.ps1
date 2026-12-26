#Requires -Version 5.1
[CmdletBinding()]
param(
 [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
 [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$AdminAlias,
 [ValidateSet('Classification','Governance')][string]$Mode = 'Classification'
)
$ErrorActionPreference='Stop'
if ($Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') { throw 'Use authorized lab domain.' }
Import-Module ExchangeOnlineManagement -RequiredVersion 3.11.1 -ErrorAction Stop
if (@(Get-ConnectionInformation | Where-Object State -eq 'Connected').Count) { throw 'Open a clean PowerShell console; existing connection detected.' }
$admin="$AdminAlias@$Tenant"
Connect-IPPSSession -UserPrincipalName $admin -ErrorAction Stop
try {
 $connections=@(Get-ConnectionInformation | Where-Object { $_.State -eq 'Connected' })
 if ($connections.Count -ne 1 -or $connections[0].UserPrincipalName -ne $admin) { throw 'Unexpected connected account. Stop.' }
 function Read-LabObjects([string]$Command,[string[]]$Properties) {
   Write-Host $Command -ForegroundColor Cyan
   if (!(Get-Command $Command -ErrorAction SilentlyContinue)) { Write-Warning 'Unavailable cmdlet: inspect role/license and portal. Not evidence of absence.'; return }
   try {
     $all=@(& $Command -ErrorAction Stop)
     $lab=@($all | Where-Object { $_.Name -like 'AB650-L5-*' -or $_.DisplayName -like 'AB650-L5-*' })
     Write-Host ("Returned {0} objects; {1} match lab naming. Names outside lab withheld." -f $all.Count,$lab.Count)
     $lab | Select-Object -Property $Properties | Format-List
   } catch { Write-Warning ("Read failed: " + $_.Exception.Message) }
 }
 if ($Mode -eq 'Classification') {
   Read-LabObjects 'Get-DlpSensitiveInformationType' @('Name','Identity','Publisher','Description')
   Read-LabObjects 'Get-Label' @('Name','DisplayName','Guid','Priority','ContentType')
   Read-LabObjects 'Get-LabelPolicy' @('Name','Guid','Enabled','Labels','ExchangeLocation')
 } else {
   Read-LabObjects 'Get-DlpCompliancePolicy' @('Name','Guid','Mode','Workload','ExchangeLocation','SharePointLocation','OneDriveLocation')
   Read-LabObjects 'Get-DlpComplianceRule' @('Name','Guid','Policy','Mode','Disabled','BlockAccess')
   Read-LabObjects 'Get-ComplianceTag' @('Name','Guid','RetentionAction','RetentionDuration','RetentionType','IsRecordLabel','Regulatory')
   Read-LabObjects 'Get-RetentionCompliancePolicy' @('Name','Guid','Mode','Enabled','SharePointLocation')
   Read-LabObjects 'Get-RetentionComplianceRule' @('Name','Guid','Policy','PublishComplianceTag')
 }
 Write-Host 'Read-only; scope, mode, label permissions and actual event evidence must be verified in Purview.' -ForegroundColor Green
} finally { Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue }
