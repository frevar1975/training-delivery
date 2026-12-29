#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$Demo,
    [switch]$Simulacion,
    [switch]$Instalar,
    [switch]$SoloValidar,
    [switch]$Listar
)

$ErrorActionPreference = 'Stop'
$auth = 'Microsoft.Graph.Authentication'
$users = 'Microsoft.Graph.Users'
$actions = 'Microsoft.Graph.Users.Actions'
$directory = 'Microsoft.Graph.Identity.DirectoryManagement'
$groups = 'Microsoft.Graph.Groups'
$governance = 'Microsoft.Graph.Identity.Governance'
$exchange = 'ExchangeOnlineManagement'
$teams = 'MicrosoftTeams'
$spo = 'Microsoft.Online.SharePoint.PowerShell'

$demos = @{
    '00.01' = @($auth, $users, $directory, $actions)
    '00.02' = @($auth, $users, $actions, $directory, $groups)
    '00.03' = @($auth, $users, $directory, $governance)
    '00.04' = @($auth, $users)
    '00.05' = @($exchange, $auth)
    '01.01' = @($auth, $directory)
    '01.02' = @()
    '01.03' = @($auth, $users, $groups, $directory)
    '01.04' = @($auth)
    '01.05' = @()
    '02.01' = @($exchange)
    '02.02' = @($teams)
    '02.03' = @($teams)
    '02.04' = @($spo, $auth)
    '02.05' = @($spo, $auth)
    '03.01' = @($auth, $users)
    '03.02' = @($auth)
    '03.03' = @($exchange, $auth)
    '03.04' = @($auth)
    '03.05' = @($auth)
    '04.01' = @($auth)
    '04.02' = @($auth)
    '04.03' = @($exchange)
    '04.04' = @()
    '05.01' = @($exchange)
    '05.02' = @($exchange)
    '06.01' = @($auth)
    '06.02' = @($auth)
    '06.03' = @()
    '07.01' = @($auth)
    '07.02' = @()
    '07.03' = @()
    '07.04' = @()
    '07.05' = @($auth)
}

$titles = @{
    '00.01' = 'Diagnostico y licencias'; '00.02' = 'Usuarios y grupos'; '00.03' = 'Roles administrativos'
    '00.04' = 'SharePoint Online'; '00.05' = 'Auditoria con Purview'
    '01.01' = 'Configuracion organizacional'; '01.02' = 'Dominios y DNS'; '01.03' = 'Licencias por grupos'
    '01.04' = 'Service Health y conectividad'; '01.05' = 'Backup y recuperacion'
    '02.01' = 'Buzones compartidos'; '02.02' = 'Teams y canales privados'; '02.03' = 'Copilot en reuniones'
    '02.04' = 'SharePoint y permisos excesivos'; '02.05' = 'Descubrimiento de Copilot'
    '03.01' = 'Alta masiva de identidades'; '03.02' = 'Grupos de seguridad y errores'
    '03.03' = 'Contactos externos e invitados B2B'; '03.04' = 'Unidades administrativas y Helpdesk'
    '03.05' = 'PIM y acceso temporal'
    '04.01' = 'Metodos de autenticacion y SSPR'
    '04.02' = 'Conditional Access Report-only'
    '04.03' = 'Defender for Office 365'
    '04.04' = 'Investigacion y capacitacion'
    '05.01' = 'Purview clasificacion y etiquetas'
    '05.02' = 'DLP retencion y DSPM'
    '06.01' = 'Copilot readiness'
    '06.02' = 'Copilot configuracion y conectores'
    '06.03' = 'Cowork y creditos'
    '07.01' = 'Agent ID y ciclo de vida'
    '07.02' = 'Agent Registry y herramientas'
    '07.03' = 'Inventario Agent 365'
    '07.04' = 'Disponibilidad y permisos'
    '07.05' = 'Operacion de IA'
}
function Show-DemoMenu {
    Write-Host ''
    Write-Host 'AB-650 | Validacion de requisitos locales v2.3.2' -ForegroundColor Cyan
    foreach ($key in ($demos.Keys | Sort-Object)) {
        Write-Host ('  {0}  {1}' -f $key, $titles[$key])
    }
    Write-Host '  Todos  Validar todos los modulos (una vez por modulo)'
    Write-Host '  0      Salir'
    Write-Host 'Ejemplo: 02.1 o 02.01. Si falta un modulo o es incompatible, se pregunta antes de instalar.'
}
function ConvertTo-DemoId {
    param([string]$Value)
    $value = $Value.Trim()
    if ($value -match '^(todos?|all|ab-650)$') { return 'Todos' }
    if ($value -match '^(\d{1,2})[.\-](\d{1,2})$') {
        return ('{0:D2}.{1:D2}' -f [int]$Matches[1], [int]$Matches[2])
    }
    return $value
}
if ($Listar) { Show-DemoMenu; exit 0 }
if ($Instalar -and $SoloValidar) {
    Write-Host '[ERROR] -Instalar y -SoloValidar son incompatibles.' -ForegroundColor Red
    exit 2
}
if ([string]::IsNullOrWhiteSpace($Demo)) {
    Show-DemoMenu
    do {
        $Demo = ConvertTo-DemoId (Read-Host 'Selecciona una demo')
        if ($Demo -in @('0','salir')) { exit 0 }
        if ($Demo -ne 'Todos' -and -not $demos.ContainsKey($Demo)) {
            Write-Host '[AVISO] Demo no valida. Elige un codigo del menu, Todos o 0.' -ForegroundColor Yellow
        }
    } until ($Demo -eq 'Todos' -or $demos.ContainsKey($Demo))
} else {
    $Demo = ConvertTo-DemoId $Demo
    if ($Demo -in @('0','salir')) { exit 0 }
    if ($Demo -ne 'Todos' -and -not $demos.ContainsKey($Demo)) {
        Write-Host "[ERROR] Demo desconocida: $Demo. Usa -Listar para ver las opciones." -ForegroundColor Red
        exit 2
    }
}
if ($Simulacion -and $Demo -ne '01.02') {
    Write-Host '[ERROR] -Simulacion solo aplica a la demo DNS 01.02.' -ForegroundColor Red
    exit 2
}
if ($PSVersionTable.PSEdition -ne 'Desktop' -or -not [Environment]::Is64BitProcess) {
    Write-Host '[ERROR] La guia requiere Windows PowerShell 5.1 de 64 bits.' -ForegroundColor Red
    Write-Host 'Abre powershell.exe -NoProfile (no pwsh.exe) y repite el comando.'
    exit 2
}
Write-Host "[OK] Windows PowerShell $($PSVersionTable.PSVersion) x64" -ForegroundColor Green

# Keep the worker processes on Windows PowerShell 5.1 module paths.
# Only known PowerShell 7 locations are excluded; custom paths are retained.
function Get-DesktopModulePath {
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $coreUserPaths = @()
    foreach ($folder in @($documents, (Join-Path $HOME 'Documents'))) {
        if ($folder) {
            $coreUserPaths += (Join-Path $folder 'PowerShell\Modules').TrimEnd('\')
        }
    }
    $coreInstallPatterns = @()
    foreach ($folder in @($env:ProgramFiles, ([Environment]::GetEnvironmentVariable('ProgramFiles(x86)')))) {
        if ($folder) {
            $root = Join-Path $folder 'PowerShell'
            $coreInstallPatterns += ('^' + [regex]::Escape($root) + '(?:\\[^\\]+)?\\Modules(?:\\|$)')
        }
    }
    $kept = @()
    $excluded = @()
    foreach ($entry in ($env:PSModulePath -split ';')) {
        $path = $entry.Trim().Trim('"').TrimEnd('\')
        if (-not $path) { continue }
        $isCore = (($coreUserPaths -contains $path) -or
            ($path -match '\\WindowsApps\\Microsoft\.PowerShell(?:Preview)?_[^\\]+\\Modules(?:\\|$)'))
        foreach ($pattern in $coreInstallPatterns) {
            if ($path -match $pattern) { $isCore = $true; break }
        }
        if ($isCore) { $excluded += $path }
        elseif ($kept -notcontains $path) { $kept += $path }
    }
    $defaults = @()
    if ($documents) { $defaults += (Join-Path $documents 'WindowsPowerShell\Modules') }
    if ($env:ProgramFiles) { $defaults += (Join-Path $env:ProgramFiles 'WindowsPowerShell\Modules') }
    $defaults += (Join-Path $PSHOME 'Modules')
    foreach ($path in $defaults) {
        if ($kept -notcontains $path) {
            $kept += $path
        }
    }
    [pscustomobject]@{
        Value = $kept -join ';'
        Excluded = @($excluded | Select-Object -Unique)
    }
}
$desktopModulePath = Get-DesktopModulePath
if ($desktopModulePath.Excluded.Count) {
    Write-Host '[RUTAS] Se aislaron rutas de PowerShell 7 para los procesos de validacion.' -ForegroundColor Yellow
    foreach ($path in $desktopModulePath.Excluded) { Write-Host "  Excluida solo del proceso de laboratorio: $path" }
    Write-Host '  Las rutas personalizadas de Windows PowerShell se conservan.'
}
function Start-DesktopValidationJob {
    param([scriptblock]$ScriptBlock, [object[]]$ArgumentList)
    $originalPath = $env:PSModulePath
    try {
        # The new worker inherits these paths before any module autoloading.
        $env:PSModulePath = $desktopModulePath.Value
        Start-Job -ArgumentList ($ArgumentList + @($desktopModulePath.Value)) -ScriptBlock $ScriptBlock
    } finally {
        # Do not change the calling console or persistent Windows settings.
        $env:PSModulePath = $originalPath
    }
}

if ($Demo -eq 'Todos') {
    $required = @($demos.Values | ForEach-Object { $_ } | Sort-Object -Unique)
} else {
    $required = @($demos[$Demo])
}
$failed = $false
if ($required.Count) {
    try {
        $release = (Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -Name Release).Release
        if ($release -lt 461808) { throw 'Version de .NET Framework insuficiente.' }
        Write-Host '[OK] .NET Framework 4.7.2 o posterior' -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] .NET Framework: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host 'Instala .NET Framework 4.7.2 o posterior antes de ejecutar las demos.'
        exit 1
    }
}
$localCommands = @()
if (($Demo -in @('01.02','Todos')) -and -not $Simulacion) { $localCommands += 'Resolve-DnsName' }
if ($Demo -in @('01.04','Todos')) { $localCommands += 'Test-NetConnection' }
foreach ($command in $localCommands) {
    if (Get-Command $command -ErrorAction SilentlyContinue) {
        Write-Host "[OK] $command" -ForegroundColor Green
    } else {
        $failed = $true
        Write-Host "[ERROR] $command no disponible. Revisa los componentes de red de Windows." -ForegroundColor Red
    }
}

$checks = @{
    'Microsoft.Graph.Authentication' = @('Connect-MgGraph', 'Invoke-MgGraphRequest')
    'Microsoft.Graph.Users' = @('Get-MgUser', 'New-MgUser')
    'Microsoft.Graph.Users.Actions' = @('Set-MgUserLicense')
    'Microsoft.Graph.Groups' = @('Get-MgGroup')
    'Microsoft.Graph.Identity.DirectoryManagement' = @('Get-MgOrganization', 'Get-MgSubscribedSku')
    'Microsoft.Graph.Identity.Governance' = @('Get-MgRoleManagementDirectoryRoleAssignment')
    ExchangeOnlineManagement = @('Connect-ExchangeOnline', 'Get-ConnectionInformation')
    MicrosoftTeams = @('Connect-MicrosoftTeams')
    'Microsoft.Online.SharePoint.PowerShell' = @('Connect-SPOService', 'Get-SPOSite')
}
if ($Demo -in @('05.01','05.02','Todos')) { $checks[$exchange] += @('Connect-IPPSSession') }
if ($Demo -in @('02.02','Todos')) { $checks[$teams] += @('Get-TeamChannel', 'Add-TeamChannelUser', 'Remove-TeamChannelUser') }
if ($Demo -in @('02.03','Todos')) { $checks[$teams] += @('Get-CsTeamsMeetingPolicy', 'Grant-CsTeamsMeetingPolicy') }
if ($Demo -in @('02.04','Todos')) { $checks[$spo] += @('Get-SPOUser', 'Set-SPOSiteGroup') }

$graphModules = @($required | Where-Object { $_ -like 'Microsoft.Graph.*' })
$services = @()
if ($graphModules.Count) {
    $services += @{ Names = $graphModules; Minimum = '2.41.2'; Exact = $true }
}
foreach ($name in @($required | Where-Object { $_ -notlike 'Microsoft.Graph.*' })) {
    $minimum = switch ($name) {
        $exchange { '3.11.1' }
        $teams { '8.1.0' }
        $spo { '16.0.0' }
    }
    $services += @{ Names = @($name); Minimum = $minimum; Exact = $false }
}



function Get-ServiceResults {
    param([hashtable]$Service, [hashtable]$Checks)
    $job = $null
    try {
        $job = Start-DesktopValidationJob -ArgumentList @($Service, $Checks) -ScriptBlock {
            param($service, $checks, [string]$cleanModulePath)
            $env:PSModulePath = $cleanModulePath
            $ErrorActionPreference = 'Stop'
            foreach ($name in $service.Names) {
                $installed = @(Get-Module -ListAvailable -Name $name | Sort-Object Version -Descending)
                $available = if ($installed.Count) { ($installed.Version | Select-Object -Unique) -join ', ' } else { 'ninguna' }
                $eligible = @($installed | Where-Object {
                    if ($service.Exact) { $_.Version -eq [version]$service.Minimum }
                    else { $_.Version -ge [version]$service.Minimum }
                })
                if (-not $eligible.Count) {
                    $state = if ($installed.Count) { 'VERSION' } else { 'FALTANTE' }
                    [pscustomobject]@{ Name = $name; State = $state; Detail = "Versiones visibles: $available"; Version = ''; Path = '' }
                    continue
                }
                $candidate = $eligible[0]
                try {
                    # Importa la ruta elegible elegida (version mas alta, o Graph exacta).
                    # Una ruta personalizada antigua no debe ocultar una version nueva.
                    $module = Import-Module -Name ($candidate.Path) -PassThru -ErrorAction Stop |
                        Where-Object Name -eq $name | Select-Object -First 1
                    if (-not $module) { throw 'La importacion no devolvio el modulo esperado.' }
                } catch {
                    [pscustomobject]@{ Name = $name; State = 'IMPORTACION'; Detail = $_.Exception.Message; Version = $candidate.Version.ToString(); Path = $candidate.Path }
                    continue
                }
                $missingCommands = @()
                foreach ($cmd in $checks[$name]) {
                    if (-not (Get-Command ($name + '\' + $cmd) -ErrorAction SilentlyContinue)) {
                        $missingCommands += $cmd
                    }
                }
                if ($missingCommands.Count) {
                    [pscustomobject]@{ Name = $name; State = 'INCOMPATIBLE'; Detail = 'Comandos faltantes: ' + ($missingCommands -join ', '); Version = $module.Version.ToString(); Path = $module.Path }
                    continue
                }
                $detail = ''
                if ($name -eq 'Microsoft.Online.SharePoint.PowerShell' -and
                    -not (Get-Command 'Microsoft.Online.SharePoint.PowerShell\Connect-SPOService').Parameters.ContainsKey('UseSystemBrowser')) {
                    $detail = 'UseSystemBrowser no esta disponible; la demo usara el inicio de sesion interactivo. Comprueba el acceso al conectar.'
                }
                [pscustomobject]@{ Name = $name; State = 'OK'; Detail = $detail; Version = $module.Version.ToString(); Path = $module.Path }
            }
        }
        if (-not (Wait-Job $job -Timeout 180)) { throw 'Tiempo agotado (180 segundos).' }
        $results = @(Receive-Job $job -ErrorAction Stop)
        if ($results.Count -ne $Service.Names.Count) { throw 'La validacion devolvio resultados incompletos.' }
        return $results
    } catch {
        foreach ($name in $Service.Names) {
            [pscustomobject]@{ Name = $name; State = 'VALIDACION'; Detail = $_.Exception.Message; Version = ''; Path = '' }
        }
    } finally {
        if ($job) { Remove-Job $job -Force -ErrorAction SilentlyContinue }
    }
}
function Show-ModuleResult {
    param($Result, [hashtable]$Service)
    $name = $Result.Name
    $versionParam = if ($Service.Exact -or $name -ne $spo) { '-RequiredVersion' } else { '-MinimumVersion' }
    switch ($Result.State) {
        'OK' {
            Write-Host "[OK] $name $($Result.Version)" -ForegroundColor Green
            if ($Result.Detail) { Write-Host "  [AVISO] $($Result.Detail)" -ForegroundColor Yellow }
        }
        { $_ -in @('FALTANTE','VERSION') } {
            $expect = if ($Service.Exact) { "exacta $($Service.Minimum)" } else { "minima $($Service.Minimum)" }
            Write-Host "[$($Result.State)] $name (version $expect). $($Result.Detail)" -ForegroundColor Yellow
            Write-Host "  Solucion: Install-Module -Name $name $versionParam $($Service.Minimum) -Repository PSGallery -Scope CurrentUser -Force"
        Write-Host '  Si ya lo instalaste en pwsh, comprueba PSModulePath desde Windows PowerShell 5.1.'
        }
        default {
            Write-Host "[ERROR] $name ($($Result.State)): $($Result.Detail)" -ForegroundColor Red
            if ($Result.Version) { Write-Host "  Version: $($Result.Version)" }
            if ($Result.Path) { Write-Host "  Ruta: $($Result.Path)" }
            Write-Host '  Abre powershell.exe -NoProfile y comprueba la importacion; no elimines modulos del sistema.'
        }
    }
}
function Install-RequiredModule {
    param([string]$Name,[hashtable]$Service,[switch]$Reparar)
    $job = $null
    # Graph permanece fijado; para SharePoint o una reparacion de otro servicio,
    # solicita la version estable mas reciente que cumpla el minimo.
    $exactInstall = $Service.Exact -or ($Name -ne $spo -and -not $Reparar)
    $target = if ($exactInstall) { "version $($Service.Minimum)" } else { "ultima estable >= $($Service.Minimum)" }
    try {
        Write-Host "[INSTALANDO] $Name ($target) para CurrentUser..." -ForegroundColor Cyan
        $job = Start-DesktopValidationJob -ArgumentList @($Name, $Service.Minimum, $exactInstall, [bool]$Reparar) -ScriptBlock {
            param($name,$minimum,$exact,$repair,[string]$cleanModulePath)
            $env:PSModulePath = $cleanModulePath
            $ErrorActionPreference = 'Stop'
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
                # A previous dependency install may already have made this module available.
                $present = @(Get-Module -ListAvailable -Name $name | Where-Object {
                    if ($name -like 'Microsoft.Graph.*') { $_.Version -eq [version]$minimum }
                    else { $_.Version -ge [version]$minimum }
                })
                if ($present.Count -and -not $repair) {
                    [pscustomobject]@{ Ok = $true; Detail = 'Ya disponible por otra instalacion; se omite descarga.' }
                    return
                }
                # No cargar PowerShellGet beta/preview por nombre: sus proxies
                # pueden fallar con GetSteppablePipeline si PSResourceGet no esta accesible.
                function Assert-OfficialGallery {
                    param([string]$Uri)
                    $source = [uri]$Uri
                    if (-not $source.IsAbsoluteUri -or $source.Scheme -ne 'https' -or
                        $source.Host -notin @('www.powershellgallery.com','powershellgallery.com')) {
                        throw "La fuente PSGallery no coincide con la galeria oficial: $Uri"
                    }
                }
                try {
                    $pm = Get-Module -ListAvailable -Name PackageManagement | Where-Object {
                        $_.Version -ge [version]'1.4.4' -and $_.Version -lt [version]'2.0' -and
                        -not $_.PrivateData.PSData.Prerelease
                    } | Sort-Object Version -Descending | Select-Object -First 1
                    $psget = Get-Module -ListAvailable -Name PowerShellGet | Where-Object {
                        $_.Version -ge [version]'2.2.5' -and $_.Version -lt [version]'2.9.0' -and
                        -not $_.PrivateData.PSData.Prerelease
                    } | Sort-Object Version -Descending | Select-Object -First 1
                    if (-not $pm -or -not $psget) { throw 'No se encontro PowerShellGet 2.2.x estable y PackageManagement 1.4.x.' }
                    Import-Module -Name ($pm.Path) -ErrorAction Stop
                    Import-Module -Name ($psget.Path) -ErrorAction Stop
                    Write-Warning "[INSTALADOR] PowerShellGet $($psget.Version) / PackageManagement $($pm.Version)"
                    $gallery = PowerShellGet\Get-PSRepository -Name PSGallery -ErrorAction Stop
                    Assert-OfficialGallery -Uri $gallery.SourceLocation
                    $provider = @(PackageManagement\Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue |
                        Where-Object { $_.Version -ge [version]'2.8.5.201' })
                    if (-not $provider.Count) {
                        $null = PackageManagement\Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force -ErrorAction Stop
                    }
                    if ($exact) {
                        $targetVersion = $minimum
                    } else {
                        $latest = PowerShellGet\Find-Module -Name $name -Repository PSGallery -MinimumVersion $minimum -ErrorAction Stop | Sort-Object Version -Descending | Select-Object -First 1
                        $targetVersion = $latest.Version.ToString()
                        if ([version]$targetVersion -lt [version]$minimum) { throw 'No hay version estable que cumpla el minimo.' }
                    }
                    $argsToInstall = @{
                        Name = $name; Scope = 'CurrentUser'; Repository = 'PSGallery'
                        RequiredVersion = $targetVersion; Force = $true; AllowClobber = $true; ErrorAction = 'Stop'
                    }
                    PowerShellGet\Install-Module @argsToInstall
                    [pscustomobject]@{ Ok = $true; Detail = "PowerShellGet: instalacion de $targetVersion finalizada. Pendiente de revalidacion." }
                    return
                } catch {
                    Write-Warning "[ALTERNATIVA] PowerShellGet estable: $($_.Exception.Message)"
                }

                # Alternativa 1: PSResourceGet nativo en Windows PowerShell 5.1, si existe.
                try {
                    $resource = Get-Module -ListAvailable -Name Microsoft.PowerShell.PSResourceGet | Where-Object {
                        -not $_.PrivateData.PSData.Prerelease -and $_.Version -ge [version]'1.0.0'
                    } | Sort-Object Version -Descending | Select-Object -First 1
                    if (-not $resource) { throw 'PSResourceGet no esta instalado para Windows PowerShell.' }
                    Import-Module -Name ($resource.Path) -ErrorAction Stop
                    $repo = Microsoft.PowerShell.PSResourceGet\Get-PSResourceRepository -Name PSGallery -ErrorAction Stop
                    Assert-OfficialGallery -Uri $repo.Uri
                    if ($exact) { $targetVersion = $minimum } else {
                        $latest = Microsoft.PowerShell.PSResourceGet\Find-PSResource -Name $name -Repository PSGallery -ErrorAction Stop | Select-Object -First 1
                        $targetVersion = $latest.Version.ToString()
                    }
                    if ([version]$targetVersion -lt [version]$minimum) { throw 'No hay version estable que cumpla el minimo.' }
                    $resourceArgs = @{
                        Name = $name; Version = $targetVersion; Scope = 'CurrentUser'
                        Repository = 'PSGallery'; TrustRepository = $true; ErrorAction = 'Stop'
                    }
                    if ($repair) { $resourceArgs.Reinstall = $true }
                    Microsoft.PowerShell.PSResourceGet\Install-PSResource @resourceArgs
                    [pscustomobject]@{ Ok = $true; Detail = "PSResourceGet Desktop: instalacion de $targetVersion finalizada. Pendiente de revalidacion." }
                    return
                } catch {
                    Write-Warning "[ALTERNATIVA] PSResourceGet Desktop: $($_.Exception.Message)"
                }

                # Alternativa 2: usar PSResourceGet incluido en PowerShell 7.4+ como
                # descargador, pero guardar dentro de WindowsPowerShell, no en PowerShell 7.
                $pwsh = Get-Command pwsh.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
                if (-not $pwsh) { throw 'PowerShellGet no funciona y no hay PSResourceGet ni pwsh.exe disponibles.' }
                $documents = [Environment]::GetFolderPath('MyDocuments')
                if ([string]::IsNullOrWhiteSpace($documents)) { throw 'No se pudo identificar la carpeta Documents de CurrentUser.' }
                $destination = Join-Path $documents 'WindowsPowerShell\Modules'
                [IO.Directory]::CreateDirectory($destination) | Out-Null
                # Las variables existen solo en este proceso aislado y su hijo.
                $env:AB650_RESOURCE_NAME = $name
                $env:AB650_RESOURCE_MIN = $minimum
                $env:AB650_RESOURCE_EXACT = if ($exact) { '1' } else { '0' }
                $env:AB650_RESOURCE_DEST = $destination
                $downloadScript = {
                    $ErrorActionPreference = 'Stop'
                    try {
                        if ($PSVersionTable.PSVersion -lt [version]'7.4') { throw 'Se requiere PowerShell 7.4 o posterior para esta alternativa.' }
                        $builtIn = Join-Path $PSHOME 'Modules\Microsoft.PowerShell.PSResourceGet\Microsoft.PowerShell.PSResourceGet.psd1'
                        if (-not (Test-Path -LiteralPath $builtIn -PathType Leaf)) { throw 'No se encontro el PSResourceGet incluido en PowerShell 7.' }
                        Import-Module -Name $builtIn -ErrorAction Stop
                        $repo = Microsoft.PowerShell.PSResourceGet\Get-PSResourceRepository -Name PSGallery -ErrorAction Stop
                        $uri = [uri]$repo.Uri
                        if (-not $uri.IsAbsoluteUri -or $uri.Scheme -ne 'https' -or
                            $uri.Host -notin @('www.powershellgallery.com','powershellgallery.com')) { throw 'PSGallery no apunta a la galeria oficial.' }
                        $name = $env:AB650_RESOURCE_NAME
                        $minimum = $env:AB650_RESOURCE_MIN
                        if ($env:AB650_RESOURCE_EXACT -eq '1') { $version = $minimum } else {
                            $latest = Microsoft.PowerShell.PSResourceGet\Find-PSResource -Name $name -Repository PSGallery -ErrorAction Stop | Select-Object -First 1
                            $version = $latest.Version.ToString()
                        }
                        if ([version]$version -lt [version]$minimum) { throw 'No hay version estable que cumpla el minimo.' }
                        Microsoft.PowerShell.PSResourceGet\Save-PSResource -Name $name -Version $version -Repository PSGallery -Path $env:AB650_RESOURCE_DEST -TrustRepository -IncludeXml -ErrorAction Stop
                        Write-Output "PSResourceGet guardo $name $version en $env:AB650_RESOURCE_DEST."
                        exit 0
                    } catch {
                        Write-Output $_.Exception.Message
                        exit 1
                    }
                }
                $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($downloadScript.ToString()))
                Write-Warning "[INSTALADOR] Usando PowerShell 7 + PSResourceGet como descargador para $destination"
                $oldPreference = $ErrorActionPreference
                try {
                    $ErrorActionPreference = 'Continue'
                    $nativeOutput = @(& $pwsh.Source -NoLogo -NoProfile -NonInteractive -EncodedCommand $encoded 2>&1)
                    $nativeExit = $LASTEXITCODE
                } finally {
                    $ErrorActionPreference = $oldPreference
                }
                $detail = ($nativeOutput | ForEach-Object { $_.ToString() }) -join ' | '
                if ($nativeExit -ne 0) { throw "PSResourceGet (PowerShell 7): $detail" }
                [pscustomobject]@{ Ok = $true; Detail = "$detail Pendiente de revalidacion en Windows PowerShell 5.1." }
            } catch {
                [pscustomobject]@{ Ok = $false; Detail = $_.Exception.Message }
            }
        }
        if (-not (Wait-Job $job -Timeout 600)) {
            throw 'Tiempo agotado (10 minutos). Puede existir una instalacion parcial; verifica antes de reintentar.'
        }
        $result = Receive-Job $job -ErrorAction Stop
        if (-not $result.Ok) { throw $result.Detail }
        Write-Host "[INFO] $($Name): $($result.Detail)" -ForegroundColor Cyan
    } catch {
        Write-Host "[ERROR DE INSTALACION] $($Name): $($_.Exception.Message)" -ForegroundColor Red
        Write-Host '  Revisa Internet, PSGallery, PowerShellGet, PackageManagement y permisos locales.'
        Write-Host '  Diagnostico: Get-Module -ListAvailable PowerShellGet,PackageManagement,Microsoft.PowerShell.PSResourceGet | Select Name,Version,Path'
        Write-Host '  Guia de reparacion: https://learn.microsoft.com/powershell/gallery/powershellget/update-powershell-51'
    } finally {
        if ($job) { Remove-Job $job -Force -ErrorAction SilentlyContinue }
    }
}
function Confirm-ModuleInstallation {
    param($Result)
    if ($SoloValidar) { return $false }
    if ($Instalar) { return $true }
    $action = if ($Result.State -eq 'FALTANTE') { 'instalar' } else { 'instalar/actualizar o reparar' }
    try {
        do {
            $answer = (Read-Host "Deseas $action $($Result.Name) desde PSGallery para CurrentUser? [S/N, Enter=N]").Trim()
            if ([string]::IsNullOrWhiteSpace($answer) -or $answer -match '^(n|no)$') { return $false }
            if ($answer -match '^(s|si|y|yes)$') { return $true }
            Write-Host 'Responde S para autorizar o N para continuar sin cambios.' -ForegroundColor Yellow
        } while ($true)
    } catch {
        Write-Host '[AVISO] No se pudo pedir confirmacion. No se instalara el modulo.' -ForegroundColor Yellow
        return $false
    }
}

Write-Host ''
Write-Host "AB-650 v2.3.2 | Validando: $Demo" -ForegroundColor Cyan
$allResults = @()
foreach ($service in $services) {
    $results = @(Get-ServiceResults -Service $service -Checks $checks)
    foreach ($result in $results) { Show-ModuleResult -Result $result -Service $service }
    # No instalar ante errores de host, procesos aislados o servicios no comprobables.
    $pending = @($results | Where-Object { $_.State -in @('FALTANTE','VERSION','INCOMPATIBLE','IMPORTACION') })
    $attempted = $false
    foreach ($item in $pending) {
        if (Confirm-ModuleInstallation -Result $item) {
            $repair = $item.State -in @('INCOMPATIBLE','IMPORTACION')
            Install-RequiredModule -Name $item.Name -Service $service -Reparar:$repair
            $attempted = $true
        } else {
            Write-Host "[OMITIDO] $($item.Name): se conserva el estado actual." -ForegroundColor Yellow
        }
    }
    if ($attempted) {
        # La instalacion puede haber creado una nueva carpeta CurrentUser.
        $desktopModulePath = Get-DesktopModulePath
        Write-Host 'Revalidando en una sesion limpia...' -ForegroundColor Cyan
        $results = @(Get-ServiceResults -Service $service -Checks $checks)
        foreach ($result in $results) { Show-ModuleResult -Result $result -Service $service }
    }
    $allResults += $results
}
$okCount = @($allResults | Where-Object State -eq 'OK').Count
$errorCount = @($allResults | Where-Object State -ne 'OK').Count
Write-Host ''
Write-Host "Resumen: $okCount modulos OK / $errorCount pendientes." -ForegroundColor Cyan
if ($failed -or $errorCount) {
    Write-Host "[PENDIENTE] AB-650 $($Demo): no continuar hasta resolver los requisitos." -ForegroundColor Red
    if (@($allResults | Where-Object { $_.State -in @('FALTANTE','VERSION','INCOMPATIBLE','IMPORTACION') }).Count) {
        Write-Host "  Ejecuta de nuevo el validador para revisar los pendientes. -Instalar autoriza los intentos sin preguntas; -SoloValidar no instala."
    }
    exit 1
}
Write-Host "[OK] AB-650 $($Demo): requisitos locales validados." -ForegroundColor Green
Write-Host 'Comprueba autenticacion, licencias y permisos del tenant en el paso de conexion.'
exit 0
