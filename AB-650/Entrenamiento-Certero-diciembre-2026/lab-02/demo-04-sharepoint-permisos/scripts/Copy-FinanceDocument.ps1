# AB-650 official exercise 2: private LAB2-Finance team site + AB650-Finance-Review. Copy only the sample document; never overwrite or change existing group membership.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*\.onmicrosoft\.com$')]
    [string]$Tenant,
    [Parameter(Mandatory=$true)]
    [string]$Admin
)
$ErrorActionPreference = 'Stop'
Write-Host ('=' * 72) -ForegroundColor DarkCyan
Write-Host 'AB-650 02.04 | DOS SITIOS, UN DOCUMENTO FICTICIO' -ForegroundColor Cyan
Write-Host 'Graph: cuenta y tenant verificados antes de crear o copiar.' -ForegroundColor Yellow
Write-Host ('=' * 72) -ForegroundColor DarkCyan

if ($Admin -notmatch '^[^@]+@[^@]+$' -or $Admin.Split('@')[-1] -ne $Tenant) {
    throw 'Administrator must belong to this lab domain.'
}
$moduleName = 'Microsoft.Graph.Authentication'
if (-not (Get-Module -Name $moduleName)) {
    $module = Get-Module -ListAvailable -Name $moduleName |
        Sort-Object Version -Descending | Select-Object -First 1
    if (-not $module) {
        $validator = Join-Path $PSScriptRoot '..\..\..\Test-DemoRequisitos.ps1'
        throw "Microsoft Graph Authentication module is missing. Run: & '$validator' -Demo '02.04'"
    }
    Import-Module -Name $module.Path -Global -ErrorAction Stop
}
$requiredScopes = @('User.Read','Group.ReadWrite.All','Sites.ReadWrite.All')
$ctx = Get-MgContext
function Test-LabGraphContext($Context) {
    return [bool]($Context -and $Context.AuthType -eq 'Delegated' -and $Context.Account -eq $Admin -and
        @($requiredScopes | Where-Object { $_ -notin $Context.Scopes }).Count -eq 0)
}
if (-not (Test-LabGraphContext $ctx)) {
    Write-Host "Connecting to Graph tenant $Tenant. Select the authorized account: $Admin" -ForegroundColor Cyan
    if ($ctx) { Disconnect-MgGraph -ErrorAction Stop | Out-Null }
    $graphConnection = @{ TenantId = $Tenant; Scopes = $requiredScopes; ContextScope = 'Process'; NoWelcome = $true; ErrorAction = 'Stop' }
    if ((Get-Command Connect-MgGraph -ErrorAction Stop).Parameters.ContainsKey('LoginHint')) {
        $graphConnection.LoginHint = $Admin
    }
    Connect-MgGraph @graphConnection | Out-Null
    $ctx = Get-MgContext
}
if (-not (Test-LabGraphContext $ctx)) {
    throw 'Graph context or consent does not match the configured administrator and required delegated scopes. No lab change was made.'
}
$prefix = $Tenant.Split('.')[0]
$reviewName = 'AB650-Finance-Review'
$reviewUrl = "https://$prefix.sharepoint.com/sites/$reviewName"
$financeName = 'LAB2-Finance'
$financeUrl = "https://$prefix.sharepoint.com/sites/$financeName"
$base = 'https://graph.microsoft.com/v1.0'
$me = Invoke-MgGraphRequest -Method GET -Uri "$base/me?`$select=id,userPrincipalName" -ErrorAction Stop
if (!$me.id -or $me.userPrincipalName -ne $Admin) { throw 'Graph signed-in account does not match the configured administrator.' }
function Get-GraphItems([string]$Uri) {
    do {
        $page = Invoke-MgGraphRequest -Method GET -Uri $Uri -ErrorAction Stop
        foreach ($item in $page.value) { $item }
        $Uri = $page.'@odata.nextLink'
    } while ($Uri)
}
function Get-OptionalGraphResource([string]$Uri) {
    try { return (Invoke-MgGraphRequest -Method GET -Uri $Uri -ErrorAction Stop) }
    catch {
        $status = $null
        try { $status = [int]$_.Exception.Response.StatusCode } catch {}
        $code = $null
        try { $code = ($_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop).error.code } catch {}
        if ($status -eq 404 -or $code -in @('itemNotFound','Request_ResourceNotFound','ResourceNotFound')) { return $null }
        throw
    }
}
function Find-FinanceGroup {
    $select = 'id,displayName,mailNickname,groupTypes,visibility,mailEnabled,securityEnabled'
    $byAlias = [Uri]::EscapeDataString("mailNickname eq '$financeName'")
    $byName = [Uri]::EscapeDataString("displayName eq '$financeName'")
    $matches = @(
        Get-GraphItems "$base/groups?`$filter=$byAlias&`$select=$select"
        Get-GraphItems "$base/groups?`$filter=$byName&`$select=$select"
    )
    return @($matches | Group-Object id | ForEach-Object { $_.Group[0] })
}
function Assert-FinanceGroup($Group, [bool]$NewGroup = $false) {
    if (!$Group.id -or $Group.displayName -ne $financeName -or $Group.mailNickname -ne $financeName -or
        'Unified' -notin $Group.groupTypes -or $Group.visibility -ne 'Private' -or !$Group.mailEnabled -or $Group.securityEnabled) {
        throw 'Existing LAB2-Finance name/alias is not the expected private Microsoft 365 group. No changes made to that group.'
    }
    for ($check = 1; $check -le 12; $check++) {
        $owners = @(Get-GraphItems "$base/groups/$($Group.id)/owners?`$select=id")
        $members = @(Get-GraphItems "$base/groups/$($Group.id)/members?`$select=id")
        if (@($owners | Where-Object { $_.id -ne $me.id }).Count -gt 0 -or
            @($members | Where-Object { $_.id -ne $me.id }).Count -gt 0) {
            throw 'LAB2-Finance has an unexpected owner/member. Review the group manually; no membership changes are made.'
        }
        if ($me.id -in $owners.id) { return }
        if (!$NewGroup) { break }
        Start-Sleep -Seconds 5
    }
    throw 'LAB2-Finance owner is not verified. If just created, wait for directory replication and retry; no membership changes are made.'

}
function Get-FinanceTeamSite {
    $groups = @(Find-FinanceGroup)
    $newGroup = $false
    if ($groups.Count -gt 1) { throw 'Multiple groups match LAB2-Finance; stop to avoid touching the wrong group.' }
    if ($groups.Count -eq 0) {
        $collision = Get-OptionalGraphResource "$base/sites/$($prefix).sharepoint.com:/sites/$financeName"
        if ($collision) { throw 'LAB2-Finance URL is occupied independently of the expected Microsoft 365 group. Review the existing site; no group created.' }
        Write-Host "Create private Microsoft 365 group/team site $financeName; owner and only initial member: $Admin."
        if ((([string](Read-Host 'Create ONLY the private LAB2-Finance lab site (YES)')).Trim()) -ne 'YES') { throw 'Canceled.' }
        $payload = @{
            displayName = $financeName; mailNickname = $financeName
            groupTypes = @('Unified'); visibility = 'Private'
            mailEnabled = $true; securityEnabled = $false
            description = 'AB-650 Lab 2 - private governed finance site'
            'owners@odata.bind' = @("$base/users/$($me.id)")
            'members@odata.bind' = @("$base/users/$($me.id)")
        }
        $created = Invoke-MgGraphRequest -Method POST -Uri "$base/groups" -Body ($payload | ConvertTo-Json -Depth 5) -ContentType 'application/json' -ErrorAction Stop
        if (!$created.id) { throw 'Group creation did not return an ID. Check the admin center before retrying.' }
        $groupId = $created.id
        $newGroup = $true
        # Directory and SharePoint provisioning are asynchronous. Never create a second group on timeout.
        $group = $null
        for ($attempt = 1; $attempt -le 18; $attempt++) {
            $group = Get-OptionalGraphResource "$base/groups/${groupId}?`$select=id,displayName,mailNickname,groupTypes,visibility,mailEnabled,securityEnabled"
            if ($group) { break }
            Start-Sleep -Seconds 5
        }
        if (!$group) { throw "LAB2-Finance group ID $groupId created; directory still provisioning. Run the same script again later, do not recreate it." }
    } else {
        $group = $groups[0]
        $groupId = $group.id
    }
    Assert-FinanceGroup $group $newGroup
    $site = $null
    for ($attempt = 1; $attempt -le 24; $attempt++) {
        $site = Get-OptionalGraphResource "$base/groups/$groupId/sites/root"
        if ($site -and $site.id) { break }
        Write-Host "[WAIT] LAB2-Finance SharePoint provisioning ($attempt/24)..."
        Start-Sleep -Seconds 5
    }
    if (!$site -or !$site.id) { throw "LAB2-Finance group $groupId exists; SharePoint site not ready yet. Retry the same script later." }
    if ($site.webUrl.TrimEnd('/') -ne $financeUrl -or $site.displayName -ne $financeName) {
        throw "Unexpected team site: $($site.webUrl). No sample document uploaded; check the group and URL."
    }
    Write-Host "[OK] Private finance team site: $($site.webUrl)" -ForegroundColor Green
    return $site
}
$name = 'Contoso_Finance_Policy.docx'
$sourcePath = "A365Lab/documents/finance/$name"
$srcSite = Invoke-MgGraphRequest -Method GET -Uri "$base/sites/root" -ErrorAction Stop
if (!$srcSite.id -or (([string]$srcSite.webUrl).TrimEnd('/') -ne "https://$prefix.sharepoint.com")) { throw 'Unexpected source tenant. No lab change was made.' }
Write-Host "[OK] Graph account and SharePoint tenant verified: $Admin" -ForegroundColor Green
$srcDrive = Invoke-MgGraphRequest -Method GET -Uri "$base/sites/root/drive" -ErrorAction Stop
$src = Invoke-MgGraphRequest -Method GET -Uri "$base/drives/$($srcDrive.id)/root:/$sourcePath" -ErrorAction Stop
if (!$src.id -or $src.name -ne $name -or $null -eq $src.file -or $src.size -le 0) { throw 'Invalid sample source.' }
$reviewSite = Invoke-MgGraphRequest -Method GET -Uri "$base/sites/$($prefix).sharepoint.com:/sites/$reviewName" -ErrorAction Stop
if ($reviewSite.webUrl.TrimEnd('/') -ne $reviewUrl -or $reviewSite.displayName -ne $reviewName) { throw 'Unexpected review site. Complete the SharePoint Prepare step first.' }
$teamSite = Get-FinanceTeamSite
$destinations = @($teamSite,$reviewSite)
# Confirm that both default libraries exist before uploading either document.
$drives = @{}
foreach ($destination in $destinations) {
    $drive = Invoke-MgGraphRequest -Method GET -Uri "$base/sites/$($destination.id)/drive" -ErrorAction Stop
    if (!$drive.id) { throw "Destination library not found: $($destination.webUrl)" }
    $drives[$destination.id] = $drive
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Get-DocumentHash([string]$Path) {
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $entry = $zip.GetEntry('word/document.xml')
        if (!$entry) { throw 'Invalid Word document.' }
        $stream = $entry.Open()
        try { return (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
        finally { $stream.Dispose() }
    } finally { $zip.Dispose() }
}
$tmp = Join-Path $env:TEMP ('AB650-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp -ErrorAction Stop | Out-Null
try {
    $localPath = Join-Path $tmp $name
    $remotePath = Join-Path $tmp 'remote.docx'
    Invoke-MgGraphRequest -Method GET -Uri "$base/drives/$($srcDrive.id)/items/$($src.id)/content" -OutputFilePath $localPath -ErrorAction Stop
    $local = Get-Item -LiteralPath $localPath -ErrorAction Stop
    if ($local.Length -ne $src.size) { throw 'Source download length mismatch.' }
    $localHash = Get-DocumentHash $localPath
    foreach ($dstSite in $destinations) {
        $dstDrive = $drives[$dstSite.id]
        $items = @()
        $next = "$base/drives/$($dstDrive.id)/root/children"
        do {
            $page = Invoke-MgGraphRequest -Method GET -Uri $next -ErrorAction Stop
            $items += $page.value
            $next = $page.'@odata.nextLink'
        } while ($next)
        $existing = @($items | Where-Object { $_.name -eq $name })
        if ($existing.Count -eq 0) {
            if ((([string](Read-Host "Copy the fictional Lab 0 document into $($dstSite.displayName) (YES)")).Trim()) -ne 'YES') { throw 'Canceled.' }
            $encoded = [Uri]::EscapeDataString($name)
            $uri = "$base/drives/$($dstDrive.id)/root:/$($encoded):/content?@microsoft.graph.conflictBehavior=fail"
            Invoke-MgGraphRequest -Method PUT -Uri $uri -InputFilePath $localPath -ContentType 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' -ErrorAction Stop | Out-Null
        } elseif ($existing.Count -eq 1 -and $null -ne $existing[0].file) {
            Write-Host '[INFO] Existing destination preserved. Checking main document XML.'
        } else { throw 'Ambiguous destination or name conflict. No overwrite.' }
        $dst = Invoke-MgGraphRequest -Method GET -Uri "$base/drives/$($dstDrive.id)/root:/$name" -ErrorAction Stop
        if (!$dst.id -or $dst.name -ne $name -or $null -eq $dst.file -or $dst.size -le 0) { throw 'Destination document not verified.' }
        Invoke-MgGraphRequest -Method GET -Uri "$base/drives/$($dstDrive.id)/items/$($dst.id)/content" -OutputFilePath $remotePath -ErrorAction Stop
        $remote = Get-Item -LiteralPath $remotePath -ErrorAction Stop
        if ($remote.Length -ne $dst.size) { throw 'Destination download length mismatch.' }
        $match = ($localHash -eq (Get-DocumentHash $remotePath))
        if (!$match) { throw 'Main Word XML differs; review manually. No overwrite performed.' }
        [PSCustomObject]@{
            Sitio = $dstSite.displayName
            Archivo = $dst.name
            BytesOriginal = $local.Length
            BytesRemoto = $remote.Length
            XMLPrincipalIdentico = $match
            URL = $dst.webUrl
        }
        Remove-Item -LiteralPath $remotePath -Force -ErrorAction SilentlyContinue
    }
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
