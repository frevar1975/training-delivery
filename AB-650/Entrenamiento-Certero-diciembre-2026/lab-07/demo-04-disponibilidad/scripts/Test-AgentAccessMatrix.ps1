#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ShowAnswers)
$ErrorActionPreference='Stop'
$data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
$c=Get-Content -LiteralPath (Join-Path $data 'agents-case.json') -Raw | ConvertFrom-Json
if ($c.source -notlike 'SYNTHETIC*') {throw 'Expected synthetic fixture.'}
Write-Host $c.source -ForegroundColor Yellow
$rows=foreach($r in $c.access) {
 $o=[ordered]@{Persona=$r.persona; AgentType=$r.agent; Available=$r.available; Preinstalled=$r.preinstalled; Shared=$r.shared; FilePermission=$r.filePermission}
 if ($ShowAnswers) {
  # simplified classroom model, not an authorization engine
  $o['MayDiscoverOrChat']=($r.available -or $r.shared)
  $o['FileAccessInExample']=($r.filePermission -and ($r.available -or $r.shared))
 }
 [pscustomobject]$o
}
$rows | Format-Table -Wrap -AutoSize
Write-Host 'SIMULATED matrix: real access also depends on identity, licensing, policies, and underlying resource permissions.'
