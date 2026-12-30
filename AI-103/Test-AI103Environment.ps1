[CmdletBinding(SupportsShouldProcess=$true)]
param([switch]$Connect,[switch]$InstallMissing,[switch]$Strict)
# La inspeccion por defecto no instala; -Connect inicia login explicito.
if($Connect -and -not $InstallMissing -and -not $WhatIfPreference){
    . (Join-Path $PSScriptRoot 'scripts\AI103.Common.ps1')
    $c=Test-AI103AzureContext -Connect
    Write-Host $c.Detail
}
& (Join-Path $PSScriptRoot 'Initialize-AI103Environment.ps1') -CheckOnly:(-not $InstallMissing) -Connect:$Connect -Strict:$Strict -WhatIf:$WhatIfPreference
