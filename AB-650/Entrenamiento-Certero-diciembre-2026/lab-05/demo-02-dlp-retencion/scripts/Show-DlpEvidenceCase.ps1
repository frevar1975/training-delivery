#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ShowAnswers)
$ErrorActionPreference='Stop'
$data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
$c=Get-Content -LiteralPath (Join-Path $data 'dlp-dspm-case.json') -Raw | ConvertFrom-Json
if ($c.source -notlike 'SYNTHETIC*') { throw 'Expected synthetic fixture.' }
Write-Host 'SYNTHETIC CASE - NOT LIVE PURVIEW EVIDENCE' -ForegroundColor Yellow
$c.dlp | Format-List
$c.retention | Format-List
$c.dspm | Format-List
if ($ShowAnswers) {
 Write-Host 'Simulation does not block. Retention and sensitivity labels are separate. A DSPM finding is a recommendation until confirmed against effective access; do not remove all permissions.'
}
