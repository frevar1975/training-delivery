#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ShowAnswers)
$ErrorActionPreference = 'Stop'
$casePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'data\case-finance.json'
$case = Get-Content -LiteralPath $casePath -Raw | ConvertFrom-Json
if ($case.source -notlike 'SYNTHETIC*') { throw 'Expected training-only evidence.' }
Write-Host 'SIMULATED EVIDENCE ONLY - NOT LIVE TENANT DATA' -ForegroundColor Yellow
Write-Host "Case: $($case.caseId); test address: $($case.recipient)"
$case.events | Sort-Object minute | Format-Table minute,signal,source,evidence -Wrap -AutoSize
Write-Host 'Questions: Which evidence confirms delivery status? Does the sign-in prove compromise? What is missing? Which control would you review?'
if ($ShowAnswers) {
    Write-Host 'Answers: quarantine confirms the sample message disposition; sign-in alone does not establish compromise or causal linkage; review correlation, sign-in details, URL-click evidence, alert scope and existing controls. Plan education; save a draft only; do not send.'
}
