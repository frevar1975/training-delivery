#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Tenant,
    [ValidateSet('Setup','List','Validate','Inventory','Create','Verify')][string]$Mode='Validate',
    [switch]$Apply,
    [switch]$InstallMissing
)
$ErrorActionPreference = 'Stop'
if ($Tenant -notmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,62}\.onmicrosoft\.com$' -or $Tenant -in @('tu-tenant.onmicrosoft.com','yourtenant.onmicrosoft.com')) { throw 'Indique un tenant de practica autorizado.' }
if ($Apply -and $Mode -ne 'Create') { throw '-Apply solo aplica a Create.' }
if ($InstallMissing -and $Mode -ne 'Setup') { throw '-InstallMissing solo aplica a Setup.' }
function Initialize-Sdk {
    $minimum = [version]'2.41.2'
    $names = @('Microsoft.Graph.Authentication','Microsoft.Graph.Users')
    $a = @(Get-Module -ListAvailable -Name $names[0] | Select-Object -ExpandProperty Version)
    $u = @(Get-Module -ListAvailable -Name $names[1] | Select-Object -ExpandProperty Version)
    $common = @($a | Where-Object { $_ -ge $minimum -and $_ -in $u } | Sort-Object -Descending -Unique)
    if ($common.Count) { $version = $common[0] }
    else {
        if (!$InstallMissing) { throw 'Ejecute Setup -InstallMissing en una consola limpia.' }
        $version = $minimum
        foreach ($name in $names) {
            if (!(Get-Module -ListAvailable -Name $name | Where-Object Version -eq $version)) {
                Write-Host "[INSTALANDO] $name $version" -ForegroundColor Yellow
                Install-Module -Name $name -RequiredVersion $version -Scope CurrentUser -Repository PSGallery -Force -ErrorAction Stop
            }
        }
    }
    foreach ($name in $names) {
        if (Get-Module -Name $name | Where-Object Version -ne $version) { throw 'Version distinta cargada. Abra pwsh -NoProfile.' }
        Import-Module $name -RequiredVersion $version -ErrorAction Stop
        Write-Host "[OK] $name $version" -ForegroundColor Green
    }
    foreach ($cmd in @('Connect-MgGraph','Get-MgUser','New-MgUser')) {
        Get-Command $cmd -ErrorAction Stop | Out-Null
        Write-Host "[OK] $cmd disponible" -ForegroundColor Green
    }
}
function Connect-LabGraph([string[]]$Scopes) {
    if (Get-MgContext) { Disconnect-MgGraph | Out-Null }
    Connect-MgGraph -TenantId $Tenant -Scopes $Scopes -ContextScope Process -NoWelcome -ErrorAction Stop
    $ctx = Get-MgContext
    if (!$ctx -or $ctx.AuthType -ne 'Delegated' -or $ctx.Account -notlike "*@$Tenant") { throw 'La cuenta debe pertenecer al dominio indicado.' }
    foreach ($s in $Scopes) { if ($ctx.Scopes -notcontains $s) { throw "Falta el permiso $s." } }
    Write-Host "[OK] Tenant $($ctx.TenantId) | $($ctx.Account)" -ForegroundColor Green
}
$properties = @('id','displayName','userPrincipalName','department','accountEnabled','assignedLicenses')
function Get-LabUser([string]$Upn) {
    $items = @(Get-MgUser -Filter "userPrincipalName eq '$Upn'" -Property $properties -ErrorAction Stop)
    if ($items.Count -gt 1) { throw 'Resultado ambiguo.' }
    if ($items.Count -eq 1) { $items[0] }
}
function New-LabPassword {
    $bytes = New-Object byte[] 24
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes); 'Aa1!' + [Convert]::ToBase64String($bytes) }
    finally { $rng.Dispose() }
}
function Get-LabRows {
    $rows = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot '../data/new-hires.csv'))
    $expected = @('ab650-l3-priya','ab650-l3-jamie','ab650-l3-alex','ab650-l3-dana','ab650-l3-sam')
    if ($rows.Count -ne $expected.Count -or (Compare-Object ($rows.MailNickname | Sort-Object) ($expected | Sort-Object))) { throw 'El CSV debe contener exactamente los cinco alias unicos del escenario.' }
    foreach ($row in $rows) {
        if ($row.DisplayName -notlike 'AB650 *' -or [string]::IsNullOrWhiteSpace($row.DisplayName)) { throw 'Nombre de prueba invalido.' }
        [pscustomobject]@{ Name=$row.DisplayName; Alias=$row.MailNickname; Upn=("$($row.MailNickname)@$Tenant") }
    }
}
function Assert-LabUser($User,$Row) {
    if (!$User.Id -or $User.Department -ne 'AB650 Lab 3' -or $User.DisplayName -ne $Row.Name -or $User.UserPrincipalName -ne $Row.Upn) { throw "Identidad fuera del escenario: $($Row.Upn)" }
}
function Get-LicenseCount($User) { @($User.AssignedLicenses | Where-Object { $_ }).Count }
function New-Result($Row,$Operation,$Status,$User,$Detail) {
    [pscustomobject]@{
        Tenant=$Tenant; Name=$Row.Name; Upn=$Row.Upn; Operation=$Operation; Status=$Status
        Id=$(if($User){$User.Id}else{''}); Enabled=$(if($User){$User.AccountEnabled}else{''})
        Licenses=$(if($User){Get-LicenseCount $User}else{''}); Detail=$Detail
    }
}
function Save-LabReport($Records) {
    $dir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'AB650/Reports/03.01'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $file = Join-Path $dir ("{0}-{1}-{2}.csv" -f $Mode,(Get-Date -Format 'yyyyMMdd-HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8)))
    $Records | Export-Csv -LiteralPath $file -NoTypeInformation -Encoding UTF8
    $Records | Format-Table Name,Upn,Operation,Status,Enabled,Licenses,Id -AutoSize
    $Records | Group-Object Status | Select-Object Name,Count | Format-Table -AutoSize
    Write-Host "Reporte local (no publicar): $file" -ForegroundColor Cyan
    if (@($Records | Where-Object Status -in @('Failed','VerificationFailed','Conflict','Missing')).Count) { throw 'Hay filas no satisfactorias. Revise el reporte antes de reintentar.' }
}
if ($Mode -eq 'Setup') { Initialize-Sdk; return }
if ($Mode -eq 'Validate') { Get-LabRows | Format-Table Name,Alias,Upn -AutoSize; return }
Initialize-Sdk
Connect-LabGraph @('User.Read.All')
if ($Mode -eq 'List') {
    Get-MgUser -All -Property $properties | Select-Object DisplayName,UserPrincipalName,Id,AccountEnabled | Format-Table -AutoSize
    return
}
$rows = @(Get-LabRows)
$inventory = @(foreach ($row in $rows) {
    $user = $null
    try {
        $user = Get-LabUser $row.Upn
        if ($user) { Assert-LabUser $user $row; New-Result $row 'Inventory' 'Recognized' $user 'Existente; no modificar.' }
        else { New-Result $row 'Inventory' 'Available' $null 'UPN libre.' }
    } catch {
        $status = if ($user) {'Conflict'} else {'Failed'}
        New-Result $row 'Inventory' $status $user 'No se pudo validar; no crear.'
    }
})
if ($Mode -eq 'Inventory' -or ($Mode -eq 'Create' -and !$Apply)) { Save-LabReport $inventory; return }
if ($Mode -eq 'Verify') {
    foreach ($item in $inventory) {
        $item.Operation = 'Verify'
        if ($item.Status -eq 'Available') { $item.Status = 'Missing'; $item.Detail = 'Cuenta no encontrada.' }
        elseif ($item.Status -eq 'Recognized') { $item.Status = 'Verified'; $item.Detail = 'Identidad comprobada; revisar Enabled y Licenses.' }
    }
    Save-LabReport $inventory
    return
}
$inventory | Format-Table Name,Upn,Status -AutoSize
if (@($inventory | Where-Object Status -in @('Failed','Conflict')).Count) { Save-LabReport $inventory; return }
if ((Read-Host 'Escriba CREAR para las cuentas de prueba faltantes') -cne 'CREAR') { Write-Host 'Cancelado. Sin cambios.'; return }
$readTenantId = (Get-MgContext).TenantId
Connect-LabGraph @('User.ReadWrite.All')
if ((Get-MgContext).TenantId -ne $readTenantId) { throw 'Cambio de tenant entre lectura y escritura.' }
$records = @(foreach ($row in $rows) {
    $created = $null; $operation = 'Inspect'; $id = $null
    try {
        $existing = Get-LabUser $row.Upn
        if ($existing) {
            Assert-LabUser $existing $row
            $operation = 'Reuse'; $id = $existing.Id
        } else {
            $operation = 'Create'
            $body = @{
                accountEnabled=$false; displayName=$row.Name; mailNickname=$row.Alias
                userPrincipalName=$row.Upn; department='AB650 Lab 3'
                passwordProfile=@{password=(New-LabPassword);forceChangePasswordNextSignIn=$true}
            }
            $created = New-MgUser -BodyParameter $body -ErrorAction Stop
            $id = $created.Id
            if (!$id) { throw 'No se recibio Object ID.' }
        }
        $verified = $null
        for ($attempt=1; $attempt -le 4; $attempt++) {
            try { $verified = Get-MgUser -UserId $id -Property $properties -ErrorAction Stop; break }
            catch { if ($attempt -eq 4) { throw }; Start-Sleep -Seconds 2 }
        }
        Assert-LabUser $verified $row
        if ($verified.Id -ne $id) { throw 'Object ID distinto.' }
        if ($operation -eq 'Create' -and ($verified.AccountEnabled -ne $false -or (Get-LicenseCount $verified) -ne 0)) { throw 'Estado de cuenta nueva no coincide.' }
        $status = if ($operation -eq 'Create') {'Created'} else {'Reused'}
        New-Result $row $operation $status $verified 'Lectura posterior por Object ID y UPN correcta.'
    } catch {
        $status = if ($id) {'VerificationFailed'} else {'Failed'}
        $result = New-Result $row $operation $status $created 'No confirmado. Revisar inventario y portal antes de reintentar.'
        if ($id) { $result.Id = $id }
        $result
    } finally { Remove-Variable body -ErrorAction SilentlyContinue }
})
Save-LabReport $records
