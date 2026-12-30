# Compatible con Windows PowerShell 5.1 y PowerShell 7.
# El contexto de Azure es exclusivamente el perfil ya autorizado de SC-500.
function Invoke-AI103Native {
    param([Parameter(Mandatory)][string]$File,[string[]]$Arguments=@())
    $ErrorActionPreference='Continue'
    $PSNativeCommandUseErrorActionPreference=$false
    $LASTEXITCODE=0
    try {
        $lines=@(& $File @Arguments 2>&1 | ForEach-Object { [string]$_ })
        $exitCode=$LASTEXITCODE
        [pscustomobject]@{Ok=($exitCode -eq 0);Code=$exitCode;Text=($lines -join [Environment]::NewLine)}
    } catch { [pscustomobject]@{Ok=$false;Code=-1;Text=$_.Exception.Message} }
}
function Get-AI103App {
    param([string[]]$Names)
    foreach($name in $Names){
        $cmd=Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if($cmd -and $cmd.Source -notmatch '\\WindowsApps\\python(3)?\.exe$'){ return [string]$cmd.Source }
    }
    return $null
}
function Update-AI103Path {
    if($env:OS -ne 'Windows_NT'){return}
    $parts=@($env:Path -split ';' | Where-Object {$_})
    foreach($scope in @('Machine','User')){
        foreach($item in @([Environment]::GetEnvironmentVariable('Path',$scope) -split ';' | Where-Object {$_})){
            $dir=[Environment]::ExpandEnvironmentVariables($item)
            if($parts -notcontains $dir){$parts += $dir}
        }
    }
    $env:Path=$parts -join ';'
}
function Get-AI103LocalRoot {
    $base=if($env:LOCALAPPDATA){$env:LOCALAPPDATA}else{Join-Path $HOME '.config'}
    Join-Path $base 'AI103-MCT'
}
function Get-AI103AzureProfile {
    $base=if($env:LOCALAPPDATA){$env:LOCALAPPDATA}else{Join-Path $HOME '.config'}
    $path=Join-Path (Join-Path $base 'SC500-Peru') 'profiles.json'
    if(-not (Test-Path -LiteralPath $path)){throw 'Perfil SC-500 privado inexistente. Configuralo con los scripts de SC-500.'}
    $data=Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    $p=$data.azure
    if($data.schemaVersion -ne 1 -or -not $p){throw 'Esquema de perfil no reconocido.'}
    foreach($id in @($p.tenantId,$p.subscriptionId)){
        if($id -notmatch '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$' -or $id -eq '00000000-0000-0000-0000-000000000000'){throw 'GUID de perfil invalido.'}
    }
    if(-not $p.admin -or $p.admin -notmatch '^[^\s@]+@[^\s@]+$'){throw 'Falta cuenta Azure autorizada en perfil SC-500.'}
    if($p.location -notmatch '^[a-z0-9-]{2,40}$'){throw 'Region del perfil invalida.'}
    foreach($other in @($data.tenants.copilot,$data.tenants.antiguo)){
        if($other -and $p.tenantId -eq $other.tenantId){throw 'Conflicto: el tenant Azure coincide con otro perfil.'}
    }
    $p
}
function Test-AI103AzureContext {
    param([switch]$Connect)
    try{
        $p=Get-AI103AzureProfile
        $az=Get-AI103App @('az.cmd','az')
        if(-not $az){throw 'Azure CLI no disponible.'}
        if($Connect){
            # Autenticacion explicita, no cambia recursos ni concede permisos.
            $login=Invoke-AI103Native $az @('login','--tenant',[string]$p.tenantId,'--output','none')
            if(-not $login.Ok){throw 'Login no completado; revisa MFA/cuenta.'}
            # Comprueba la identidad en el tenant antes de seleccionar la suscripcion.
            $probe=Invoke-AI103Native $az @('account','show','--subscription',[string]$p.subscriptionId,'-o','json')
            if(-not $probe.Ok){throw 'Suscripcion autorizada no accesible.'}
            $verify=$probe.Text | ConvertFrom-Json
            if($verify.tenantId -ne $p.tenantId -or $verify.id -ne $p.subscriptionId -or $verify.user.name -ne $p.admin -or $verify.user.type -ne 'user' -or $verify.state -ne 'Enabled'){throw 'Cuenta, tenant o suscripcion no coinciden con el perfil autorizado.'}
            $sel=Invoke-AI103Native $az @('account','set','--subscription',[string]$p.subscriptionId)
            if(-not $sel.Ok){throw 'No se pudo seleccionar la suscripcion.'}
        }
        $r=Invoke-AI103Native $az @('account','show','-o','json','--only-show-errors')
        if(-not $r.Ok){throw 'No hay sesion Azure utilizable; ejecuta -Connect si corresponde.'}
        $a=$r.Text | ConvertFrom-Json
        if($a.tenantId -ne $p.tenantId -or $a.id -ne $p.subscriptionId -or $a.user.name -ne $p.admin -or $a.user.type -ne 'user' -or $a.state -ne 'Enabled'){throw 'Contexto activo distinto del perfil Azure autorizado. No continuar.'}
        [pscustomobject]@{Ok=$true;Detail="Cuenta, tenant y suscripcion coinciden. Region preferida: $($p.location).";Profile=$p;Az=$az}
    }catch{
        [pscustomobject]@{Ok=$false;Detail=$_.Exception.Message;Profile=$null;Az=$null}
    }
}
