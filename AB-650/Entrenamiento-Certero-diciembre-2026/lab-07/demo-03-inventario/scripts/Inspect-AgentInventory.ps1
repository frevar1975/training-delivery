#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ShowAnswers)
$ErrorActionPreference='Stop'
$data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
$c=Get-Content -LiteralPath (Join-Path $data 'agents-case.json') -Raw | ConvertFrom-Json
if ($c.source -notlike 'SYNTHETIC*') {throw 'Expected synthetic fixture.'}
Write-Host $c.source -ForegroundColor Yellow
$c.inventory | Select-Object registryId,name,publisher,agentId,agentOwner,risk,activity,sessions | Format-Table -Wrap -AutoSize
if ($ShowAnswers) {
 $missing=@($c.inventory | Where-Object { [string]::IsNullOrWhiteSpace($_.agentOwner) })
 Write-Host 'Records without Agent 365 owner, based on field not name:'
 $missing | Select-Object registryId,name,agentId | Format-Table -AutoSize
 Write-Host 'Pending and unavailable sessions remain unknown, never zero.'
}
