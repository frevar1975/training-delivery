#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}\.onmicrosoft\.com$')][string]$Tenant,
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$AdminAlias,
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$')][string]$GroupAlias = 'ab650-l4-finance'
)
$ErrorActionPreference = 'Stop'
if ($Tenant -match '^(tu-tenant|yourtenant|tenant-example)\.') { throw 'Specify the authorized lab tenant.' }
Import-Module ExchangeOnlineManagement -RequiredVersion 3.11.1 -ErrorAction Stop
if (!$AdminAlias) { $AdminAlias = Read-Host 'Authorized lab administrator alias (before @)' }
if ($AdminAlias -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$') { throw 'Invalid administrator alias.' }
$admin = "$AdminAlias@$Tenant"
if (@(Get-ConnectionInformation | Where-Object { $_.State -eq 'Connected' }).Count) { throw 'Existing Exchange Online connection. Open a new clean console.' }
Connect-ExchangeOnline -UserPrincipalName $admin -ShowBanner:$false -ErrorAction Stop
try {
    $connection = @(Get-ConnectionInformation | Where-Object { $_.UserPrincipalName -eq $admin -and $_.State -eq 'Connected' })
    if ($connection.Count -ne 1) { throw 'Expected exactly one matching active Exchange Online connection. Use a clean console.' }
    if (@(Get-ConnectionInformation | Where-Object { $_.State -eq 'Connected' }).Count -ne 1) { throw 'Multiple connected tenants. Use a clean console.' }
    function Read-Section([string]$Title,[string]$Command,[string[]]$Properties) {
        Write-Host "`n$Title" -ForegroundColor Cyan
        if (!(Get-Command $Command -ErrorAction SilentlyContinue)) { Write-Warning "$Command unavailable: RBAC/licensing. Not evidence of absence."; return }
        try {
            $rows = @(& $Command -ErrorAction Stop)
            if (!$rows.Count) { Write-Warning 'No objects returned; check preset and built-in protections separately.' }
            else { $rows | Select-Object -Property $Properties | Format-List }
        } catch { Write-Warning "$Command failed; review access in portal: $($_.Exception.Message)" }
    }
    $group = $GroupAlias
    Write-Host "Target mail-enabled group: $group" -ForegroundColor Cyan
    try {
        $g = Get-DistributionGroup -Identity $group -ErrorAction Stop
        $g | Select-Object DisplayName,PrimarySmtpAddress,RecipientTypeDetails | Format-List
        Get-DistributionGroupMember -Identity $g.Identity -ResultSize Unlimited | Select-Object DisplayName,PrimarySmtpAddress,RecipientTypeDetails | Format-Table -AutoSize
    } catch { Write-Warning "Group lookup unavailable: $($_.Exception.Message). Create only in portal if approved." }
    Read-Section 'Inbound anti-spam policies' 'Get-HostedContentFilterPolicy' @('Name','SpamAction','HighConfidenceSpamAction','PhishSpamAction','HighConfidencePhishAction')
    Read-Section 'Inbound anti-spam rules' 'Get-HostedContentFilterRule' @('Name','State','Priority','HostedContentFilterPolicy','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Anti-phishing policies' 'Get-AntiPhishPolicy' @('Name','EnableSpoofIntelligence','EnableMailboxIntelligence','EnableTargetedUserProtection','EnableTargetedDomainsProtection','AuthenticationFailAction')
    Read-Section 'Anti-phishing rules' 'Get-AntiPhishRule' @('Name','State','Priority','AntiPhishPolicy','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Safe Links policies' 'Get-SafeLinksPolicy' @('Name','EnableSafeLinksForEmail','EnableSafeLinksForTeams','EnableSafeLinksForOffice','ScanUrls')
    Read-Section 'Safe Links rules' 'Get-SafeLinksRule' @('Name','State','Priority','SafeLinksPolicy','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Safe Attachments policies' 'Get-SafeAttachmentPolicy' @('Name','Enable','Action')
    Read-Section 'Safe Attachments rules' 'Get-SafeAttachmentRule' @('Name','State','Priority','SafeAttachmentPolicy','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Preset protection EOP rules' 'Get-EOPProtectionPolicyRule' @('Name','State','Priority','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Preset protection Defender rules' 'Get-ATPProtectionPolicyRule' @('Name','State','Priority','SentTo','SentToMemberOf','RecipientDomainIs','ExceptIfSentToMemberOf')
    Read-Section 'Built-in Defender protection' 'Get-ATPBuiltInProtectionRule' @('Name','ExceptIfSentTo','ExceptIfSentToMemberOf','ExceptIfRecipientDomainIs')
    Write-Host 'Read-only snapshot. Policy objects alone do NOT prove effective protection: compare rules, priorities, exceptions, presets and actual recipient.' -ForegroundColor Yellow
} finally {
    Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue
}
