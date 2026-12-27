# AB-650 Demo 02.4 - use only a dedicated lab tenant and sample users.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*\.onmicrosoft\.com$')]
    [string]$Tenant,
    [Parameter(Mandatory=$true)]
    [string]$Admin,
    [Parameter(Mandatory=$true)]
    [ValidateSet('Connect','Inspect','Prepare','Begin','Remediate','Status')]
    [string]$Action,
    [switch]$Reconnect
)
$ErrorActionPreference = 'Stop'
# Console headings are informative only; keep cmdlet output and authorization checks intact.
$stageTitles = @{
    Connect = 'CONEXION | Verificar el tenant'
    Inspect = 'DIAGNOSTICO | Identidad del sitio'
    Prepare = 'LINEA BASE | Grupos y minimo privilegio'
    Begin = 'EXPOSICION CONTROLADA | Read temporal'
    Remediate = 'REMEDIACION | Retirar solo el Read excesivo'
    Status = 'VERIFICACION | Estado de los grupos'
}
$stageNotes = @{
    Connect = 'Comprueba el tenant de destino antes de operar.'
    Inspect = 'Solo lectura: URL, plantilla y propietario.'
    Prepare = 'Finance conserva Read; Internal conserva sus usuarios sin Read.'
    Begin = 'Simulacion de exceso de acceso en el sitio dedicado.'
    Remediate = 'No se elimina el sitio, el documento ni integrantes del grupo.'
    Status = 'Muestra los grupos de prueba, no el acceso efectivo global.'
}
Write-Host ('=' * 72) -ForegroundColor DarkCyan
Write-Host ("AB-650 02.04 | " + $stageTitles[$Action]) -ForegroundColor Cyan
Write-Host $stageNotes[$Action] -ForegroundColor Yellow
Write-Host ('=' * 72) -ForegroundColor DarkCyan

$prefix = $Tenant.Split('.')[0]
$siteName = 'AB650-Finance-Review'
$siteUrl = "https://$prefix.sharepoint.com/sites/$siteName"
$finance = 'AB650-Review-Finance'
$internal = 'AB650-Review-Internal'
$members = @{
    $finance = @("PattiF@$Tenant")
    $internal = @("DiegoS@$Tenant","NestorW@$Tenant")
}
if ($Admin -notmatch '^[^@]+@[^@]+$' -or $Admin.Split('@')[-1] -ne $Tenant) {
    throw 'Administrator must belong to this lab domain.'
}
# Windows PowerShell 5.1: validate the real tenant in every invocation, including
# a fresh console. Import an already loaded module instead of mixing versions.
function Initialize-LabSharePointConnection {
    $moduleName = 'Microsoft.Online.SharePoint.PowerShell'
    if (-not (Get-Module -Name $moduleName)) {
        $module = Get-Module -ListAvailable -Name $moduleName |
            Sort-Object Version -Descending | Select-Object -First 1
        if (-not $module) {
            $validator = Join-Path $PSScriptRoot '..\..\..\Test-DemoRequisitos.ps1'
            throw "SharePoint Online module is missing. Run: & '$validator' -Demo '02.04'"
        }
        Import-Module -Name $module.Path -Global -ErrorAction Stop
    }

    $adminUrl = "https://$prefix-admin.sharepoint.com"
    $rootUrl = "https://$prefix.sharepoint.com"
    # Get-SPOSite against the exact root is a read-only tenant check. A list
    # from an unknown existing session is not sufficient to identify the tenant.
    $connected = $false
    if (-not $Reconnect) {
        try {
            $root = Get-SPOSite -Identity $rootUrl -ErrorAction Stop
            $connected = $root -and (([string]$root.Url).TrimEnd('/') -eq $rootUrl)
        } catch {
            Write-Host '[INFO] No verified connection for the requested tenant. Interactive sign-in is required.' -ForegroundColor Yellow
        }
    }
    if (-not $connected) {
        Write-Host "Connecting to $adminUrl. Select the authorized account: $Admin" -ForegroundColor Cyan
        $connection = @{ Url = $adminUrl; ErrorAction = 'Stop' }
        if ((Get-Command Connect-SPOService -ErrorAction Stop).Parameters.ContainsKey('UseSystemBrowser')) {
            $connection.UseSystemBrowser = $true
        } else {
            Write-Host '[INFO] This module version uses the interactive login without UseSystemBrowser.'
        }
        try {
            Connect-SPOService @connection | Out-Null
            $root = Get-SPOSite -Identity $rootUrl -ErrorAction Stop
        } catch {
            throw "SharePoint connection failed for $adminUrl. Sign in as $Admin with SharePoint administrator permission. No lab change was made. $($_.Exception.Message)"
        }
        if (!$root -or (([string]$root.Url).TrimEnd('/') -ne $rootUrl)) {
            throw "SharePoint tenant could not be verified: $rootUrl. No lab change was made."
        }
    }
    # Connect-SPOService has no supported account parameter for interactive
    # sign-in. The root URL confirms the tenant, not the connected user's UPN.
    Write-Host "[OK] SharePoint tenant verified: $rootUrl" -ForegroundColor Green
    Write-Host "Configured administrator: $Admin. Use -Reconnect to select the correct account if needed."
}
Initialize-LabSharePointConnection
if ($Action -eq 'Connect') { return }

function Normalize-Login([string]$Login) {
    return ($Login -split '\|')[-1].Trim().ToLowerInvariant()
}
function Get-SiteDifferences($Site) {
    if (!$Site) { return 'Site not found.' }
    if (([string]$Site.Url).TrimEnd('/') -ne $siteUrl) { "URL: expected $siteUrl; actual $($Site.Url)" }
    if ($Site.Title -ne $siteName) { "Title: expected $siteName; actual $($Site.Title)" }
    if ($Site.Template -ne 'SITEPAGEPUBLISHING#0') { "Template: expected SITEPAGEPUBLISHING#0; actual $($Site.Template)" }
    if ((Normalize-Login $Site.Owner) -ne (Normalize-Login $Admin)) {
        "Owner: expected $Admin; actual $($Site.Owner). Correct the configured admin alias; do not change the site owner."
    }
}
function Assert-Site {
    $s = Get-SPOSite -Identity $siteUrl -ErrorAction Stop
    $differences = @(Get-SiteDifferences $s)
    if ($differences.Count) {
        throw ("Lab site preflight failed. No permission changes authorized. " + ($differences -join ' | '))
    }
}
if ($Action -eq 'Inspect') {
    $sites = @(Get-SPOSite -Limit All -ErrorAction Stop | Where-Object { $_.Url -eq $siteUrl })
    if ($sites.Count -eq 0) {
        Write-Host "[INFO] Lab site does not exist. Prepare can create it after confirmation. Configured administrator: $Admin"
        return
    }
    if ($sites.Count -gt 1) { throw 'Multiple matching lab sites. Stop.' }
    $s = Get-SPOSite -Identity $siteUrl -ErrorAction Stop
    $s | Select-Object Url,Title,Template,Owner
    Write-Host "Configured administrator: $Admin"
    $differences = @(Get-SiteDifferences $s)
    if ($differences.Count) { $differences | ForEach-Object { Write-Warning $_ } }
    else { Write-Host '[OK] Lab site identity and owner match.' -ForegroundColor Green }
    return
}
function Get-CheckedGroup([string]$Name) {
    $g = Get-SPOSiteGroup -Site $siteUrl -Group $Name -ErrorAction Stop
    if (!$g -or $g.LoginName -ne $Name -or
        (Normalize-Login $g.OwnerLoginName) -ne (Normalize-Login $Admin)) {
        throw "Group identity or owner mismatch: $Name. Expected owner: $Admin; actual: $($g.OwnerLoginName). Review existing group; no automatic takeover."
    }
    $roles = @($g.Roles | Where-Object { $_ })
    if (@($roles | Where-Object { [string]$_ -ne 'Read' }).Count -gt 0) {
        throw "Unexpected permission levels in $Name. Review manually."
    }
    $known = @($members[$Name] | ForEach-Object { Normalize-Login $_ })
    $actual = @(Get-SPOUser -Site $siteUrl -Group $Name -Limit All -ErrorAction Stop |
        ForEach-Object { Normalize-Login $_.LoginName })
    if (@($actual | Where-Object { $_ -notin $known }).Count -gt 0) {
        throw "Unexpected members in $Name. No automated change."
    }
    return $g
}
if ($Action -eq 'Prepare') {
    Write-Host "Lab site: $siteUrl | Configured administrator: $Admin"
    $sites = @(Get-SPOSite -Limit All -ErrorAction Stop |
        Where-Object { $_.Url -eq $siteUrl })
    if ($sites.Count -gt 1) { throw 'Multiple matching lab sites. Stop.' }
    if ($sites.Count -eq 1) {
        Assert-Site
        # Validate both existing groups before asking to change any permissions.
        $existing = @(Get-SPOSiteGroup -Site $siteUrl -Limit 1000 -ErrorAction Stop)
        foreach ($name in @($finance,$internal)) {
            if ($name -in $existing.LoginName) { $null = Get-CheckedGroup $name }
        }
    }
    if ($sites.Count -eq 0) {
        $deleted = @(Get-SPODeletedSite -Limit All -ErrorAction Stop |
            Where-Object { $_.Url -eq $siteUrl })
        if ($deleted.Count -gt 0) { throw 'URL reserved in recycle bin; do not delete existing site.' }
    }
    if ((([string](Read-Host 'Prepare ONLY the dedicated site and sample groups (YES)')).Trim()) -ne 'YES') { throw 'Canceled.' }
    if ($sites.Count -eq 0) {
        New-SPOSite -Title $siteName -Url $siteUrl -Owner $Admin -Template 'SITEPAGEPUBLISHING#0' -StorageQuota 1024 -ErrorAction Stop | Out-Null
    }
    Assert-Site
    $existing = @(Get-SPOSiteGroup -Site $siteUrl -Limit 1000 -ErrorAction Stop)
    foreach ($name in @($finance,$internal)) {
        if ($name -notin $existing.LoginName) {
            New-SPOSiteGroup -Site $siteUrl -Group $name -PermissionLevels 'Read' -ErrorAction Stop | Out-Null
            # This group was just created by this run, so assigning the confirmed lab admin is safe.
            $created = Get-SPOSiteGroup -Site $siteUrl -Group $name -ErrorAction Stop
            if ((Normalize-Login $created.OwnerLoginName) -ne (Normalize-Login $Admin)) {
                Set-SPOSiteGroup -Site $siteUrl -Identity $name -Owner $Admin -ErrorAction Stop | Out-Null
            }
        }
        $g = Get-CheckedGroup $name
        # Prepare starts from a safe baseline, before adding any missing users.
        if ($name -eq $internal -and $g.Roles -contains 'Read') {
            Set-SPOSiteGroup -Site $siteUrl -Identity $name -PermissionLevelsToRemove 'Read' -ErrorAction Stop | Out-Null
        }
        if ($name -eq $finance -and $g.Roles -notcontains 'Read') {
            Set-SPOSiteGroup -Site $siteUrl -Identity $name -PermissionLevelsToAdd 'Read' -ErrorAction Stop | Out-Null
        }
        $actual = @(Get-SPOUser -Site $siteUrl -Group $name -Limit All -ErrorAction Stop |
            ForEach-Object { Normalize-Login $_.LoginName })
        foreach ($upn in $members[$name]) {
            if ((Normalize-Login $upn) -notin $actual) {
                Add-SPOUser -Site $siteUrl -Group $name -LoginName $upn -ErrorAction Stop | Out-Null
            }
        }
    }
}
Assert-Site
$f = Get-CheckedGroup $finance
$i = Get-CheckedGroup $internal
if ($Action -in @('Begin','Remediate')) {
    foreach ($name in @($finance,$internal)) {
        $actual = @(Get-SPOUser -Site $siteUrl -Group $name -Limit All -ErrorAction Stop |
            ForEach-Object { Normalize-Login $_.LoginName })
        foreach ($upn in $members[$name]) {
            if ((Normalize-Login $upn) -notin $actual) { throw "Missing expected member in $name. Run Prepare." }
        }
    }
}
if ($Action -eq 'Begin') {
    if ($f.Roles -notcontains 'Read') { throw 'Finance baseline missing. Run Prepare.' }
    if ($i.Roles -notcontains 'Read') {
        if ((([string](Read-Host 'Temporarily grant Read to the sample Internal group (YES)')).Trim()) -ne 'YES') { throw 'Canceled.' }
        Set-SPOSiteGroup -Site $siteUrl -Identity $internal -PermissionLevelsToAdd 'Read' -ErrorAction Stop | Out-Null
    }
}
if ($Action -eq 'Remediate' -and $i.Roles -contains 'Read') {
    Set-SPOSiteGroup -Site $siteUrl -Identity $internal -PermissionLevelsToRemove 'Read' -ErrorAction Stop | Out-Null
}
$f = Get-CheckedGroup $finance
$i = Get-CheckedGroup $internal
if ($Action -in @('Prepare','Remediate') -and ($f.Roles -notcontains 'Read' -or $i.Roles -contains 'Read')) {
    throw 'Safe baseline not confirmed. Check permissions before leaving the demo.'
}
if ($Action -eq 'Begin' -and $i.Roles -notcontains 'Read') { throw 'Lab grant not verified.' }
Write-Host ''
Write-Host 'RESULTADO | Permisos asignados a los grupos del laboratorio' -ForegroundColor Cyan
Write-Host ("Finance : " + $(if ($f.Roles -contains 'Read') {'Read'} else {'Sin Read'})) -ForegroundColor Green
if ($i.Roles -contains 'Read') {
    Write-Host 'Internal: Read (exposicion de prueba)' -ForegroundColor Yellow
} else {
    Write-Host 'Internal: sin Read por este grupo' -ForegroundColor Green
}
Write-Host 'Comprueba permisos efectivos con Check Permissions y la cuenta del usuario.' -ForegroundColor Cyan
$f,$i | Select-Object LoginName,Roles,Users
# This reports the app-specific groups only, not the complete effective access.
