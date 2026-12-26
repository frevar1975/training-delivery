#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ShowAnswers)
$ErrorActionPreference='Stop'
$data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
$c=Get-Content -LiteralPath (Join-Path $data 'agents-case.json') -Raw | ConvertFrom-Json
if ($c.source -notlike 'SYNTHETIC*') {throw 'Expected synthetic fixture.'}
Write-Host $c.source -ForegroundColor Yellow
$c.requests | Select-Object id,name,state,audience,permissions,tools | Format-Table -Wrap -AutoSize
$c.tools | Select-Object id,name,state,consent | Format-Table -AutoSize
if ($ShowAnswers) {
 $c.requests | Select-Object id,decision | Format-Table -Wrap
 $c.tools | Select-Object id,decision | Format-Table -Wrap
}
Write-Host 'Pending requests, Registry availability, Agent ID and tool approval are different states. No approval or consent submitted.'
