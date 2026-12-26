#Requires -Version 5.1
[CmdletBinding()]
param([ValidateRange(1,100000)][int]$BudgetCredits=100,[ValidateRange(1,100)][int]$AlertPercent=80)
$ErrorActionPreference='Stop'
$data=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
$rows=@(Import-Csv -LiteralPath (Join-Path $data 'cowork-credits.csv'))
if (!$rows.Count -or @($rows | Where-Object { $_.Source -ne 'SYNTHETIC' -or $_.Credits -notmatch '^\d+$' }).Count) { throw 'Expected numeric synthetic credits only.' }
$actual=($rows | ForEach-Object {[int]$_.Credits} | Measure-Object -Sum).Sum
$percent=[math]::Round(100*$actual/$BudgetCredits,2)
Write-Host 'SYNTHETIC CREDITS - NOT BILLING OR LIVE CONSUMPTION' -ForegroundColor Yellow
$rows | Format-Table Group,User,Task,Credits -AutoSize
[pscustomobject]@{ScenarioBudget=$BudgetCredits; ExampleCredits=$actual; PercentUsed=$percent; Remaining=[math]::Max(0,$BudgetCredits-$actual); AlertThresholdPercent=$AlertPercent; ThresholdReached=($percent -ge $AlertPercent)} | Format-List
Write-Host 'A low limit is not an access control; find the identity-based spending policy that grants access. No API/billing invoked.'
