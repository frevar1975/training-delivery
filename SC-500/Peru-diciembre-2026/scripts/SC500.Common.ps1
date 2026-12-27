# SC-500 Perú - funciones compartidas. PowerShell 7.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
function Write-Info([string]$Text) { Write-Host "[INFO] $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text) { Write-Host "[OK] $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) { Write-Host "[WARN] $Text" -ForegroundColor Yellow }
function Invoke-Az {
    $result = & az @args
    if ($LASTEXITCODE -ne 0) { throw "Azure CLI devolvió $LASTEXITCODE. Detén el paso, revisa el mensaje anterior y ejecuta Inspect antes de reintentar." }
    $result
}
function Invoke-AzJson {
    $json = Invoke-Az @args -o json
    if (-not $json) { throw 'Azure CLI no devolvió JSON.' }
    $json | ConvertFrom-Json
}
function Assert-Context {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw 'Instala Azure CLI y abre otra consola PowerShell 7.' }
    $account = Invoke-AzJson account show
    if ($account.tenantId -ne $TenantId -or $account.id -ne $SubscriptionId) {
        throw "Contexto incorrecto. Ejecuta por separado: az login --tenant $TenantId; luego az account set --subscription $SubscriptionId. No pegues otros comandos durante el login."
    }
    if ($ExpectedAccount -and $account.user.name -ne $ExpectedAccount) { throw "Cuenta Azure incorrecta. Selecciona la cuenta autorizada del perfil Azure y verifica az account show; no uses la del MCT." }
    Write-Info "Perfil Azure actual | Tenant: $($account.tenantId) | Suscripción: $($account.id) | Cuenta: $($account.user.name)"
}
function Confirm-LabChange {
    if (-not $Apply) { throw 'Acción de escritura. Revisa alcance/costo; vuelve a ejecutar con -Apply.' }
    $confirmation = "SC500-$Demo-$Action"
    if ((Read-Host "Solo entorno autorizado. Escribe $confirmation para continuar") -cne $confirmation) { throw 'Acción cancelada.' }
}
function Get-LabGroup {
    if ((Invoke-Az group exists -n $Rg -o tsv).Trim() -eq 'true') {
        $g = Invoke-AzJson group show -n $Rg
        if (-not $g.tags -or -not $g.tags.PSObject.Properties['SC500Lab'] -or $g.tags.PSObject.Properties['SC500Lab'].Value -ne "PE-$Demo-$Suffix") {
            throw "El grupo $Rg ya existe pero no pertenece a esta demo (marca SC500Lab incorrecta). No modificar ni eliminar."
        }
        return $g
    }
    return $null
}
function Ensure-LabGroup {
    if (-not (Get-LabGroup)) {
        Invoke-Az group create -n $Rg -l $Location --tags "SC500Lab=PE-$Demo-$Suffix" 'Purpose=TrainingOnly' -o none
    }
    Write-Ok "Grupo controlado: $Rg"
}
function Require-LabGroup {
    if (-not (Get-LabGroup)) { throw 'No hay grupo preparado. Ejecuta Prepare o sigue la ruta gráfica.' }
}
function Remove-LabGroup {
    if (Get-LabGroup) {
        Invoke-Az group delete -n $Rg --yes --no-wait -o none
        Write-Info 'Eliminación iniciada; verifica hasta que az group exists devuelva false. No se purgan vaults.'
    } else { Write-Info 'El grupo no existe; no hay recursos Azure de esta demo para borrar.' }
}
function Get-LabUser {
    if (-not $TestUser) { throw 'Especifica -TestUser con UPN del usuario de laboratorio (no administrador).' }
    $u = Invoke-AzJson ad user show --id $TestUser
    if ($u.userPrincipalName -ne $TestUser) { throw 'UPN no coincide.' }
    $account = Invoke-AzJson account show
    if ($account.user.name -eq $TestUser) { throw 'Utiliza un usuario de prueba distinto de la cuenta administrativa.' }
    $u
}
function Get-ExactRole([string]$Principal,[string]$Role,[string]$Scope) {
    @(Invoke-AzJson role assignment list --assignee $Principal --scope $Scope --all | Where-Object { $_.scope -eq $Scope -and $_.roleDefinitionName -eq $Role })
}
function Ensure-Role([string]$Principal,[string]$Type,[string]$Role,[string]$Scope) {
    if (-not (Get-ExactRole $Principal $Role $Scope)) {
        Invoke-Az role assignment create --assignee-object-id $Principal --assignee-principal-type $Type --role $Role --scope $Scope -o none
    }
    Write-Ok "Asignación presente: $Role; la propagación puede tardar."
}
function Remove-ExactRole([string]$Principal,[string]$Role,[string]$Scope) {
    foreach ($assignment in (Get-ExactRole $Principal $Role $Scope)) { Invoke-Az role assignment delete --ids $assignment.id -o none }
}
function Test-ExpectedAzError([string[]]$Arguments,[string]$Pattern) {
    $result = & az @Arguments 2>&1
    $code = $LASTEXITCODE
    if ($code -eq 0) { throw 'La operación fue permitida cuando debía denegarse. Revisa alcance, propagación y permisos antes de continuar.' }
    if (($result | Out-String) -notmatch $Pattern) { throw "Error distinto al esperado: $($result | Out-String)" }
    Write-Ok "Denegación esperada comprobada: $Pattern"
}
function New-LabStorage([string]$Name) {
    Ensure-LabGroup
    $exists = @(Invoke-AzJson storage account list -g $Rg | Where-Object name -eq $Name)
    if (-not $exists) {
        Invoke-Az storage account create -g $Rg -n $Name -l $Location --sku Standard_LRS --kind StorageV2 --https-only true --min-tls-version TLS1_2 --allow-blob-public-access false --default-action Deny -o none
    }
}
function New-LabVault([string]$Name) {
    Ensure-LabGroup
    $existing = @(Invoke-AzJson keyvault list -g $Rg | Where-Object name -eq $Name)
    if (-not $existing) {
        Invoke-Az keyvault create -g $Rg -n $Name -l $Location --enable-rbac-authorization true --retention-days 7 -o none
    }
    $v = Invoke-AzJson keyvault show -g $Rg -n $Name
    if (-not $v.properties.enableRbacAuthorization) { throw 'Vault no usa Azure RBAC. No modificar un vault existente.' }
    $v.id
}
