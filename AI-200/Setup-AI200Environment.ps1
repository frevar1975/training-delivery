# AI-200 MCT: Windows PowerShell 5.1 / PowerShell 7. Solo instala herramientas locales.
# Default: detecta e instala lo que falta. -CheckOnly inspecciona; -WhatIf simula.
[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='Low')]
param(
    [ValidatePattern('^([0-2][0-9])$')][string]$Lab='00',
    [switch]$CheckOnly,
    [switch]$Connect,
    [switch]$Strict
)
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
$script:CanInstall = -not $CheckOnly -and -not $WhatIfPreference
$script:IsWindowsHost = $env:OS -eq 'Windows_NT'
$script:Results = New-Object 'System.Collections.Generic.List[object]'
$script:LogFile = $null
$localBase = if($env:LOCALAPPDATA){$env:LOCALAPPDATA}else{Join-Path $HOME '.config'}
$script:ToolsRoot = Join-Path $localBase 'AI200-Tools'
$script:Root = $PSScriptRoot
$script:InstallerCmdlet = $PSCmdlet
if($script:CanInstall -and $script:IsWindowsHost){
    try{
        $logDir=Join-Path $script:ToolsRoot 'logs'
        New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        $script:LogFile=Join-Path $logDir ("Setup-AI200-{0}.log" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
    }catch{Write-Host '[AVISO] No se pudo crear el log local; continuaremos en consola.' -ForegroundColor Yellow}
}
function Log-Line {
    param([string]$Text)
    if($script:LogFile){try{Add-Content -LiteralPath $script:LogFile -Value $Text -Encoding UTF8}catch{}}
}
function Add-Result {
    param([string]$Name,[ValidateSet('OK','INSTALADO','PENDIENTE','MANUAL','NO APLICA','PLAN')][string]$State,[string]$Detail)
    $script:Results.Add([pscustomobject]@{Requisito=$Name;Estado=$State;Detalle=$Detail})
    $color=switch($State){'OK'{'Green'} 'INSTALADO'{'Green'} 'PENDIENTE'{'Yellow'} 'MANUAL'{'Yellow'} 'PLAN'{'Cyan'} default{'DarkGray'}}
    $line="[$State] $Name | $Detail"
    Write-Host $line -ForegroundColor $color
    Log-Line $line
}
function Invoke-NativeSafe {
    param([Parameter(Mandatory)][string]$Executable,[string[]]$Arguments=@())
    # Aislar las preferencias para que stderr/exit code nativo no termine el script (incl. PS 5.1).
    $ErrorActionPreference='Continue'
    $PSNativeCommandUseErrorActionPreference=$false
    $LASTEXITCODE=0
    try {
        $lines=@(& $Executable @Arguments 2>&1 | ForEach-Object { [string]$_ })
        $exitCode=$LASTEXITCODE
        return [pscustomobject]@{Ok=($exitCode -eq 0);ExitCode=$exitCode;Text=($lines -join [Environment]::NewLine)}
    }catch{
        return [pscustomobject]@{Ok=$false;ExitCode=-1;Text=$_.Exception.Message}
    }
}
function Refresh-ProcessPath {
    # No replace la sesion ni borra expresiones del PATH; solamente agrega elementos faltantes.
    $Current=@($env:Path -split ';' | Where-Object {$_})
    foreach($scope in @('Machine','User')){
        try{$paths=[Environment]::GetEnvironmentVariable('Path',$scope)}catch{$paths=''}
        foreach($part in @($paths -split ';' | Where-Object {$_})){
            $p=[Environment]::ExpandEnvironmentVariables($part)
            if($Current -notcontains $p){$Current+= $p}
        }
    }
    $env:Path=$Current -join ';'
}
function Add-DirectoryToPath {
    param([string]$Directory,[switch]$Persist)
    if(-not $Directory -or -not (Test-Path -LiteralPath $Directory -PathType Container)){return}
    if(($env:Path -split ';') -notcontains $Directory){$env:Path="$env:Path;$Directory"}
    if($Persist -and $script:CanInstall -and $script:IsWindowsHost){
        try{
            $old=[Environment]::GetEnvironmentVariable('Path','User')
            $machine=[Environment]::GetEnvironmentVariable('Path','Machine')
            $allPaths=@(($old+';'+$machine) -split ';' | Where-Object {$_} | ForEach-Object {[Environment]::ExpandEnvironmentVariables($_)})
            if($allPaths -notcontains $Directory){
                $new=if($old){$old.TrimEnd(';')+';'+$Directory}else{$Directory}
                [Environment]::SetEnvironmentVariable('Path',$new,'User')
                Log-Line 'PATH de usuario actualizado para herramienta local.'
            }
        }catch{Log-Line 'No fue posible persistir PATH; reinicia terminal o agrega ruta manualmente.'}
    }
}
function Find-App {
    param([string[]]$Names,[string[]]$Fallbacks=@())
    foreach($name in $Names){
        $cmd=Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if($cmd -and $cmd.Source){
            if($name -match '^python(\.exe)?$' -and $cmd.Source -match '\\WindowsApps\\python\.exe$'){continue}
            return [string]$cmd.Source
        }
    }
    foreach($path in $Fallbacks){
        if($path -and (Test-Path -LiteralPath $path -PathType Leaf)){
            Add-DirectoryToPath (Split-Path -Parent $path)
            return $path
        }
    }
    return $null
}
function New-Probe {
    param([bool]$Exists,[bool]$Ok,[string]$Version,[string]$Path='')
    [pscustomobject]@{Exists=$Exists;Ok=$Ok;Version=$Version;Path=$Path}
}
function Probe-Tool {
    param([string[]]$Names,[string[]]$Arguments,[string[]]$Fallbacks=@(),[string]$Pattern='')
    $exe=Find-App -Names $Names -Fallbacks $Fallbacks
    if(-not $exe){return (New-Probe $false $false 'No encontrado')}
    $r=Invoke-NativeSafe $exe $Arguments
    $first=@($r.Text -split '[\r\n]+' | Where-Object {$_}) | Select-Object -First 1
    $ok=$r.Ok
    if($Pattern){$ok=$ok -and ($r.Text -match $Pattern)}
    if(-not $first){$first="codigo $($r.ExitCode)"}
    return (New-Probe $true $ok ([string]$first) $exe)
}
function Probe-Pwsh {
    if($PSVersionTable.PSVersion.Major -ge 7){return (New-Probe $true $true ([string]$PSVersionTable.PSVersion) (Join-Path $PSHOME 'pwsh.exe'))}
    $exe=Find-App @('pwsh.exe','pwsh') @("$env:ProgramFiles\PowerShell\7\pwsh.exe")
    if(-not $exe){return (New-Probe $false $false 'Windows PowerShell 5.1; falta PowerShell 7')}
    $r=Invoke-NativeSafe $exe @('-NoLogo','-NoProfile','-Command','$PSVersionTable.PSVersion.ToString()')
    return (New-Probe $true ($r.Ok -and $r.Text -match '^([7-9]|[1-9][0-9]+)\.') $r.Text $exe)
}
function Probe-Python {
    $py=Find-App @('py.exe','py')
    $candidates=@()
    if($py){
        $candidates+=,[pscustomobject]@{Path=$py;Args=@('-3','--version')}
        $candidates+=,[pscustomobject]@{Path=$py;Args=@('-3.12','--version')}
    }
    $exe=Find-App @('python.exe','python') @("$env:LOCALAPPDATA\Programs\Python\Python312\python.exe","$env:ProgramFiles\Python312\python.exe")
    if($exe){$candidates+=,[pscustomobject]@{Path=$exe;Args=@('--version')}}
    $found=$false
    foreach($candidate in $candidates){
        $r=Invoke-NativeSafe $candidate.Path $candidate.Args
        if($r.Ok -and $r.Text -match 'Python (\d+)\.(\d+)(\.\d+)?'){
            $found=$true
            $v=$Matches[0]
            if([int]$Matches[1] -gt 3 -or ([int]$Matches[1] -eq 3 -and [int]$Matches[2] -ge 12)){
                return (New-Probe $true $true $v $candidate.Path)
            }
        }
    }
    if($found){return (New-Probe $true $false 'Python presente, pero se requiere 3.12+')}
    return (New-Probe $false $false 'Python 3.12+ no encontrado')
}
function Probe-Psql {
    $locations=@()
    if($env:ProgramFiles){
        $locations+=@(Get-ChildItem -Path (Join-Path $env:ProgramFiles 'PostgreSQL\*\bin\psql.exe') -File -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object FullName)
    }
    $locations+= (Join-Path $script:ToolsRoot 'postgresql-17.12-4\bin\psql.exe')
    $p=Probe-Tool @('psql.exe','psql') @('--version') $locations 'psql \(PostgreSQL\)'
    return $p
}
function Probe-Code {
    Probe-Tool @('code.cmd','code') @('--version') @("$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd","$env:ProgramFiles\Microsoft VS Code\bin\code.cmd")
}
function Probe-Az {
    $p=Probe-Tool @('az.cmd','az.exe','az') @('--version') @("$env:ProgramFiles\Microsoft SDKs\Azure\CLI2\wbin\az.cmd","${env:ProgramFiles(x86)}\Microsoft SDKs\Azure\CLI2\wbin\az.cmd") 'azure-cli'
    return $p
}
function Probe-Func {
    $npmDir=if($env:APPDATA){Join-Path $env:APPDATA 'npm'}else{''}
    $locations=@("$env:ProgramFiles\Microsoft\Azure Functions Core Tools\func.exe")
    if($npmDir){Add-DirectoryToPath $npmDir; $locations+= (Join-Path $npmDir 'func.cmd')}
    Probe-Tool @('func.exe','func.cmd','func') @('--version') $locations '(?m)^4\.\d+'
}
function Is-InstallAllowed {
    param([string]$Name,[string]$Action)
    if(-not $script:IsWindowsHost){Add-Result $Name 'MANUAL' 'Solo se instala automaticamente en Windows.';return $false}
    if($CheckOnly){Add-Result $Name 'PENDIENTE' 'Falta; modo solo comprobacion.';return $false}
    if($WhatIfPreference){
        Add-Result $Name 'PLAN' $Action
        return $false
    }
    if(-not $script:InstallerCmdlet.ShouldProcess($Name,$Action)){Add-Result $Name 'PENDIENTE' 'Instalacion no autorizada/omitida.';return $false}
    return $true
}
function Install-Winget {
    param([string]$Id)
    $wg=Find-App @('winget.exe','winget')
    if(-not $wg){return [pscustomobject]@{Ok=$false;ExitCode=-1;Text='WinGet no encontrado. Instala App Installer de Microsoft Store o habilitalo.'}}
    Write-Host "  Instalando paquete $Id..." -ForegroundColor Cyan
    $r=Invoke-NativeSafe $wg @('install','--exact','--id',$Id,'--source','winget','--silent','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
    Log-Line ("WinGet {0}: codigo {1}" -f $Id,$r.ExitCode)
    if(-not $r.Ok){Log-Line $r.Text}
    Refresh-ProcessPath
    return $r
}
function Ensure-Package {
    param([string]$Name,[scriptblock]$Probe,[string]$Id,[switch]$AllowSideBySide)
    try{
        $before=& $Probe
        if($before.Ok){Add-Result $Name 'OK' $before.Version;return}
        if($before.Exists -and -not $AllowSideBySide){
            Add-Result $Name 'MANUAL' ("Existe pero no pasa la prueba: "+$before.Version+". No se reemplaza automaticamente.")
            return
        }
        if(-not (Is-InstallAllowed $Name "Instalar $Id via WinGet")){return}
        $installed=Install-Winget $Id
        $after=& $Probe
        if($after.Ok){Add-Result $Name 'INSTALADO' $after.Version}
        else{
            $detail=if($installed.Ok){'Instalado segun WinGet; cerrar/abrir terminal y volver a validar.'}else{"WinGet codigo $($installed.ExitCode). Revisar log/instalador; continuar."}
            Add-Result $Name 'PENDIENTE' $detail
        }
    }catch{Add-Result $Name 'PENDIENTE' ("No se pudo completar; "+$_.Exception.Message)}
}
function Install-PortablePsql {
    # EDB publica esta revision y SHA-256 en su sitio oficial. Sin servicio PostgreSQL.
    $url='https://get.enterprisedb.com/postgresql/postgresql-17.12-4-windows-x64-binaries.zip'
    $hash='a8cc32b7b87f849fe02f53a07a08f5f3fea1941bd607d347f1454e0502806a08'
    $dest=Join-Path $script:ToolsRoot 'postgresql-17.12-4'
    $temp=Join-Path $script:ToolsRoot ('.psql-'+[guid]::NewGuid().ToString('N'))
    $zip=Join-Path $temp 'postgresql.zip'
    if(Test-Path -LiteralPath $dest){return [pscustomobject]@{Ok=$false;Text='Destino portable ya existe pero no valida; revisar sin sobrescribir.'}}
    if([Environment]::Is64BitOperatingSystem -eq $false){return [pscustomobject]@{Ok=$false;Text='Paquete portable x64 no compatible con este equipo.'}}
    try{
        New-Item -ItemType Directory -Path $temp -Force | Out-Null
        Write-Host '  Descargando binarios PostgreSQL 17.12 (ZIP oficial, puede tardar)...' -ForegroundColor Cyan
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        $actual=(Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
        if($actual -ne $hash){throw 'SHA-256 del ZIP no coincide; no se extrae.'}
        Add-Type -AssemblyName System.IO.Compression
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive=[IO.Compression.ZipFile]::OpenRead($zip)
        try{
            $entries=@($archive.Entries | Where-Object { $_.FullName -match '(^|/)bin/psql\.exe$' })
            if($entries.Count -ne 1){throw 'No se encontro una unica carpeta bin/psql.exe en ZIP.'}
            $prefix=$entries[0].FullName.Substring(0,$entries[0].FullName.Length-'psql.exe'.Length)
            $stage=Join-Path $temp 'portable'
            $bin=Join-Path $stage 'bin'
            New-Item -ItemType Directory -Path $bin -Force | Out-Null
            foreach($entry in $archive.Entries){
                if(-not $entry.FullName.StartsWith($prefix,[StringComparison]::Ordinal)){continue}
                $name=$entry.FullName.Substring($prefix.Length)
                # Solo archivos del nivel bin (EXE/DLL y otros archivos); sin rutas absolutas ni anidadas.
                if(-not $name -or $name.Contains('/') -or $name.Contains('\') -or $name -in @('.','..') -or $name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0){continue}
                $target=Join-Path $bin $name
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$target,$false)
            }
            if(-not (Test-Path -LiteralPath (Join-Path $bin 'psql.exe'))){throw 'No se extrajo psql.exe.'}
        }finally{$archive.Dispose()}
        if(Test-Path -LiteralPath $dest){throw 'Destino creado concurrentemente; no se reemplaza.'}
        Move-Item -LiteralPath $stage -Destination $dest
        Add-DirectoryToPath -Directory (Join-Path $dest 'bin') -Persist
        Log-Line 'PostgreSQL portable: SHA-256 verificado; bin extraido; sin servicio instalado.'
        return [pscustomobject]@{Ok=$true;Text='ZIP SHA-256 verificado y bin extraido.'}
    }catch{return [pscustomobject]@{Ok=$false;Text=$_.Exception.Message}}
    finally{if(Test-Path -LiteralPath $temp){try{Remove-Item -LiteralPath $temp -Recurse -Force}catch{Log-Line 'No se pudo borrar carpeta temporal propia.'}}}
}
function Ensure-Psql {
    try{
        $p=Probe-Psql
        if($p.Ok){
            if($script:CanInstall -and $script:InstallerCmdlet.ShouldProcess((Split-Path -Parent $p.Path),'Mantener ruta de cliente psql en PATH usuario')){Add-DirectoryToPath -Directory (Split-Path -Parent $p.Path) -Persist}
            Add-Result 'PostgreSQL Client (psql)' 'OK' $p.Version;return
        }
        if($p.Exists){Add-Result 'PostgreSQL Client (psql)' 'MANUAL' 'psql presente pero incompatible/no ejecuta; no sobrescribir.';return}
        if(-not (Is-InstallAllowed 'PostgreSQL Client (psql)' 'Descargar ZIP EDB x64 y verificar SHA-256')){return}
        $r=Install-PortablePsql
        $after=Probe-Psql
        if($r.Ok -and $after.Ok){Add-Result 'PostgreSQL Client (psql)' 'INSTALADO' $after.Version}
        else{Add-Result 'PostgreSQL Client (psql)' 'PENDIENTE' ($r.Text+' Si falla un DLL, revisa runtime VC++ x64; no instalar servidor local.')}
    }catch{Add-Result 'PostgreSQL Client (psql)' 'PENDIENTE' $_.Exception.Message}
}
function Ensure-Functions {
    try{
        $probe=Probe-Func
        if($probe.Ok){Add-Result 'Azure Functions Core Tools v4' 'OK' $probe.Version;return}
        if($probe.Exists){Add-Result 'Azure Functions Core Tools v4' 'MANUAL' "Existe func pero no es v4 valida ($($probe.Version)); no se desinstalara ni sobrescribira.";return}
        # Node/npm solo se requieren como mecanismo de instalacion de Core Tools.
        Ensure-Package 'Node.js LTS / npm' { Probe-Tool @('npm.cmd','npm') @('--version') @("$env:ProgramFiles\nodejs\npm.cmd") '^\d+\.' } 'OpenJS.NodeJS.LTS'
        if(-not (Is-InstallAllowed 'Azure Functions Core Tools v4' 'Instalar azure-functions-core-tools@4 mediante npm')){return}
        $npm=Find-App @('npm.cmd','npm.exe','npm') @("$env:ProgramFiles\nodejs\npm.cmd")
        if(-not $npm){Add-Result 'Azure Functions Core Tools v4' 'PENDIENTE' 'Falta npm; reiniciar terminal cuando Node.js este instalado.';return}
        Write-Host '  Instalando Azure Functions Core Tools 4... (puede tardar)' -ForegroundColor Cyan
        $r=Invoke-NativeSafe $npm @('install','-g','azure-functions-core-tools@4','--unsafe-perm','true')
        if(-not $r.Ok){Log-Line $r.Text}
        $prefix=Invoke-NativeSafe $npm @('config','get','prefix')
        if($prefix.Ok -and $prefix.Text.Trim()){Add-DirectoryToPath $prefix.Text.Trim()}
        Refresh-ProcessPath
        $after=Probe-Func
        if($after.Ok){Add-Result 'Azure Functions Core Tools v4' 'INSTALADO' $after.Version}
        else{Add-Result 'Azure Functions Core Tools v4' 'PENDIENTE' "npm codigo $($r.ExitCode). Revisar log/reabrir PowerShell."}
    }catch{Add-Result 'Azure Functions Core Tools v4' 'PENDIENTE' $_.Exception.Message}
}
function Ensure-CodeExtensions {
    param([object[]]$Items)
    $code=Probe-Code
    if(-not $code.Ok){foreach($x in $Items){Add-Result $x.Name 'PENDIENTE' 'VS Code CLI no disponible.'};return}
    foreach($x in $Items){
        try{
            $listed=Invoke-NativeSafe $code.Path @('--list-extensions')
            if(-not $listed.Ok){Add-Result $x.Name 'PENDIENTE' 'VS Code no pudo listar extensiones; no se instala a ciegas.';continue}
            $existing=@($listed.Text -split '[\r\n]+' | ForEach-Object { $_.Trim().ToLowerInvariant() })
            if($existing -contains $x.Id.ToLowerInvariant()){Add-Result $x.Name 'OK' $x.Id;continue}
            if(-not (Is-InstallAllowed $x.Name ("Instalar extension VS Code "+$x.Id))){continue}
            Write-Host "  Instalando extension $($x.Id)..." -ForegroundColor Cyan
            $r=Invoke-NativeSafe $code.Path @('--install-extension',$x.Id)
            if(-not $r.Ok){Log-Line $r.Text}
            $again=Invoke-NativeSafe $code.Path @('--list-extensions')
            $after=@($again.Text -split '[\r\n]+' | ForEach-Object { $_.Trim().ToLowerInvariant() })
            if($again.Ok -and $after -contains $x.Id.ToLowerInvariant()){Add-Result $x.Name 'INSTALADO' $x.Id}
            else{Add-Result $x.Name 'PENDIENTE' "No se verifico instalacion; codigo $($r.ExitCode). Revisar log/Marketplace."}
        }catch{Add-Result $x.Name 'PENDIENTE' $_.Exception.Message}
    }
}
function Get-RedisExtension {
    param([string]$Az)
    $r=Invoke-NativeSafe $Az @('extension','show','--name','redisenterprise','--output','json','--only-show-errors')
    if(-not $r.Ok){return (New-Probe $false $false 'No encontrado o no accesible')}
    try{
        $obj=$r.Text | ConvertFrom-Json
        $ver=[version](($obj.version -split '-')[0])
        return (New-Probe $true ($ver -ge [version]'2.75.0') ([string]$obj.version))
    }catch{return (New-Probe $true $false 'Version no legible')}
}
function Ensure-RedisExtension {
    try{
        $az=Probe-Az
        if(-not $az.Ok){Add-Result 'Azure CLI redisenterprise' 'PENDIENTE' 'Azure CLI no disponible.';return}
        $before=Get-RedisExtension $az.Path
        if($before.Ok){Add-Result 'Azure CLI redisenterprise' 'OK' $before.Version;return}
        $verb=if($before.Exists){'update'}else{'add'}
        if(-not (Is-InstallAllowed 'Azure CLI redisenterprise' "$verb extension redisenterprise (solo local)")){return}
        $r=Invoke-NativeSafe $az.Path @('extension',$verb,'--name','redisenterprise','--only-show-errors')
        if(-not $r.Ok){Log-Line $r.Text}
        $after=Get-RedisExtension $az.Path
        if($after.Ok){Add-Result 'Azure CLI redisenterprise' 'INSTALADO' $after.Version}
        else{Add-Result 'Azure CLI redisenterprise' 'PENDIENTE' "No se verifico >=2.75.0; codigo $($r.ExitCode). Revisar red/politica."}
    }catch{Add-Result 'Azure CLI redisenterprise' 'PENDIENTE' $_.Exception.Message}
}
function Check-AzureProfile {
    try{
        $az=Probe-Az
        if(-not $az.Ok){Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Azure CLI no disponible.';return}
        $sc=Join-Path (Split-Path -Parent $script:Root) 'SC-500\Peru-diciembre-2026'
        $reader=Join-Path $sc 'Get-SC500LocalProfile.ps1'
        if(-not (Test-Path -LiteralPath $reader)){Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Lector SC-500 no disponible. Sincronizar el repo completo.';return}
        $profile=& $reader -Profile azure
        if(-not $profile.admin){Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Cuenta autorizada no configurada en perfil SC-500.';return}
        if($Connect){
            if($WhatIfPreference){Add-Result 'Contexto TENANT AZURE' 'PLAN' 'Autenticacion explicita omitida por WhatIf.';return}
            try{& (Join-Path $sc 'Connect-SC500AzureProfile.ps1')}catch{}
        }
        # El JSON contiene datos de identidad: no se imprime ni escribe al log.
        $r=Invoke-NativeSafe $az.Path @('account','show','-o','json','--only-show-errors')
        if(-not $r.Ok){Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Sin sesion CLI; ejecuta Test-AI200Environment.ps1 -Lab 00 -Connect cuando corresponda.';return}
        $a=$r.Text | ConvertFrom-Json
        if($a.state -eq 'Enabled' -and $a.tenantId -eq $profile.tenantId -and $a.id -eq $profile.subscriptionId -and $a.user.name -eq $profile.admin){
            Add-Result 'Contexto TENANT AZURE' 'OK' ("Cuenta, tenant y suscripcion coinciden; region perfil "+$profile.location)
        }else{Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Contexto no coincide. No se cambia la suscripcion automaticamente.'}
    }catch{Add-Result 'Contexto TENANT AZURE' 'MANUAL' 'Perfil incompleto, no accesible o contexto invalido; revisar SC-500.'}
}
# Inicio. No se cierra el shell ni se corta el resto por una dependencia ausente.
Write-Host "=== LAB 00 / AI-200 : validacion y preparacion del equipo ===" -ForegroundColor Cyan
Write-Host ("Modo: "+$(if($CheckOnly){'VALIDAR SOLAMENTE'}elseif($WhatIfPreference){'PLAN (sin cambios)'}else{'INSTALAR FALTANTES'}))
Write-Host 'No crea VMs, recursos, proveedores, roles, licencias ni despliegues en Azure.'
Refresh-ProcessPath
$wg=Probe-Tool @('winget.exe','winget') @('--version')
if($wg.Ok){Add-Result 'WinGet' 'OK' $wg.Version}else{Add-Result 'WinGet' 'MANUAL' 'Si falta alguna herramienta, instala App Installer desde Microsoft Store; las instalaciones no dependientes de WinGet continuan.'}
$catalog=$null
try{$catalog=Get-Content -LiteralPath (Join-Path $script:Root 'data\labs.json') -Raw | ConvertFrom-Json}catch{}
$item=if($catalog){$catalog.labs | Where-Object id -eq $Lab | Select-Object -First 1}else{$null}
if($Lab -ne '00' -and -not $item){Add-Result "Lab $Lab" 'MANUAL' 'Inventario no disponible; se validaran requisitos generales.'}
$all=$Lab -eq '00' -or -not $item
$local=-not $all -and $item.tenant -eq 'local'
Ensure-Package 'PowerShell 7' { Probe-Pwsh } 'Microsoft.PowerShell' -AllowSideBySide
Ensure-Package 'Git' { Probe-Tool @('git.exe','git') @('--version') @("$env:ProgramFiles\Git\cmd\git.exe") 'git version' } 'Git.Git'
Ensure-Package 'VS Code' { Probe-Code } 'Microsoft.VisualStudioCode'
Ensure-Package 'Python 3.12+' { Probe-Python } 'Python.Python.3.12' -AllowSideBySide
if($all -or -not $local){Ensure-Package 'Azure CLI' { Probe-Az } 'Microsoft.AzureCLI'}
if($all -or ($item -and $item.topic -eq 'azure-kubernetes-service')){
    Ensure-Package 'kubectl' { Probe-Tool @('kubectl.exe','kubectl') @('version','--client') @() 'Client Version' } 'Kubernetes.kubectl'
}
if($all -or ($item -and $item.topic -eq 'azure-database-postgresql')){Ensure-Psql}
if($all -or $Lab -in @('23','24')){
    Ensure-Functions
    $extensions=@([pscustomobject]@{Name='Azure Functions extension';Id='ms-azuretools.vscode-azurefunctions'})
    if($all -or $Lab -eq '23'){
        $extensions+= [pscustomobject]@{Name='GitHub Copilot';Id='GitHub.copilot'}
        $extensions+= [pscustomobject]@{Name='GitHub Copilot Chat';Id='GitHub.copilot-chat'}
    }
    if($all -or $Lab -eq '24'){$extensions+= [pscustomobject]@{Name='Azurite';Id='Azurite.azurite'}}
    if($all){
        $extensions+= [pscustomobject]@{Name='Ruff (recomendado)';Id='charliermarsh.ruff'}
        $extensions+= [pscustomobject]@{Name='YAML (recomendado)';Id='redhat.vscode-yaml'}
    }
    Ensure-CodeExtensions $extensions
    if($all -or $Lab -eq '23'){Add-Result 'Acceso a GitHub Copilot' 'MANUAL' 'Inicia sesion en VS Code con tu cuenta autorizada y verifica Agent Mode/licencia; no se compra ni asigna licencia.'}
    if($all -or $Lab -eq '24'){Add-Result 'Azurite en ejecucion' 'MANUAL' 'Iniciar Blob, Queue y Table desde VS Code al hacer Lab 24; no se ejecuta permanentemente.'}
}
if($all -or ($item -and $item.topic -eq 'azure-managed-redis')){Ensure-RedisExtension}
if($all -or -not $local){
    Check-AzureProfile
    Add-Result 'Roles, cuotas, region, SKU y costo Azure' 'MANUAL' 'Validar antes de cada lab; no se crea ni contrata ningun recurso.'
}else{Add-Result 'Contexto Azure' 'NO APLICA' 'Laboratorio local; no requiere una suscripcion.'}
Write-Host "`n=== RESUMEN ===" -ForegroundColor Cyan
$script:Results | Format-Table -AutoSize -Wrap | Out-Host
$pending=@($script:Results | Where-Object Estado -eq 'PENDIENTE')
$manual=@($script:Results | Where-Object Estado -eq 'MANUAL')
$installed=@($script:Results | Where-Object Estado -eq 'INSTALADO')
Write-Host "Instalados: $($installed.Count) | Pendientes: $($pending.Count) | Revision manual: $($manual.Count)"
if($script:LogFile){Write-Host "Log local: $script:LogFile"}
if($PSVersionTable.PSVersion.Major -lt 7){Write-Host 'Abre pwsh -NoLogo y repite la comprobacion; no se termina esta consola.' -ForegroundColor Yellow}
if($pending.Count -or $manual.Count){Write-Host 'Puedes repetir este script. No reinstala requisitos que ya pasan la prueba.' -ForegroundColor Yellow}
if($Strict -and ($pending.Count -or $manual.Count)){throw "Hay requisitos pendientes o de revision manual; no continuar con despliegues."}
