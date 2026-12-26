#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$data = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'data'
# Original lab-only pattern. Regex match is not Purview classifier telemetry.
$pattern = '(?i)\bABF-[0-9]{8}-[A-Z]\b'
$rows = @(foreach ($f in @('SIT-Match.txt','SIT-NearMiss.txt')) {
    $expected = $f -eq 'SIT-Match.txt'
    foreach ($line in Get-Content -LiteralPath (Join-Path $data $f)) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $actual = [regex]::IsMatch($line,$pattern)
        [pscustomobject]@{ File=$f; Value=$line; Expected=$expected; Actual=$actual; Pass=($actual -eq $expected) }
    }
})
$rows | Format-Table -AutoSize
if (!$rows.Count -or @($rows | Where-Object { !$_.Pass }).Count) { throw 'Local regex fixture failed.' }
Write-Host 'LOCAL TEST ONLY: validate the same sample files in Purview SIT tester. No tenant changes.' -ForegroundColor Green
Write-Host "Pattern: $pattern"
