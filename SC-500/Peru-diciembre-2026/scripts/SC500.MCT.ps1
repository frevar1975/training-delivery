# Funciones de lectura para tenant Microsoft 365 de laboratorio.
# No utiliza Azure CLI, no asigna licencias y nunca llama a endpoints de escritura.
$ErrorActionPreference = 'Stop'

function Connect-SC500Mct {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][guid]$TenantId,
        [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$ExpectedAccount,
        [Parameter(Mandatory)][string[]]$Scopes,
        [switch]$UseDeviceCode
    )
    if ($TenantId -eq [guid]::Empty) { throw 'Tenant ID vacío (usa el GUID real de Entra Overview).' }
    if (-not (Get-Module -ListAvailable Microsoft.Graph.Authentication)) {
        throw 'Falta Microsoft.Graph.Authentication. Ejecuta Install-Module Microsoft.Graph.Authentication -Scope CurrentUser en PowerShell 7, revisa el origen y vuelve a intentar.'
    }
    Import-Module Microsoft.Graph.Authentication -ErrorAction Stop
    $ctx = Get-MgContext
    $missing = @($Scopes | Where-Object { $_ -notin @($ctx.Scopes) })
    if ($ctx -and $ctx.TenantId -eq $TenantId.ToString() -and $ctx.Account -eq $ExpectedAccount -and
        $ctx.AuthType -eq 'Delegated' -and $ctx.ContextScope -eq 'Process' -and -not $missing.Count) {
        Write-Host '[INFO] Reutilizando sesión Graph del proceso verificada.' -ForegroundColor Cyan
    } else {
        if ($ctx) { Disconnect-MgGraph -ErrorAction Stop | Out-Null }
        Write-Host "[INFO] Selecciona esta cuenta al iniciar sesión: $ExpectedAccount" -ForegroundColor Cyan
        Write-Host "[INFO] Tenant esperado: $TenantId | Permisos solicitados (lectura): $($Scopes -join ', ')" -ForegroundColor Cyan
        $params = @{TenantId=$TenantId.ToString();Scopes=$Scopes;ContextScope='Process';LoginHint=$ExpectedAccount;NoWelcome=$true;ErrorAction='Stop'}
        if ($UseDeviceCode) { $params['UseDeviceCode'] = $true }
        Connect-MgGraph @params
        $ctx = Get-MgContext
    }
    if (-not $ctx -or $ctx.TenantId -ne $TenantId.ToString() -or $ctx.Account -ne $ExpectedAccount -or $ctx.AuthType -ne 'Delegated' -or $ctx.ContextScope -ne 'Process') {
        if ($ctx) { Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null }
        throw 'El tenant, la cuenta o el tipo de sesión Graph no coincide. No se consultaron datos. Repite seleccionando la cuenta MCT correcta.'
    }
    $missing = @($Scopes | Where-Object { $_ -notin @($ctx.Scopes) })
    if ($missing.Count) { throw "Permisos de lectura no concedidos: $($missing -join ', '). No ampliar a permisos de escritura; usa el portal autorizado." }
    Write-Host "[OK] Tenant: $($ctx.TenantId) | Cuenta: $($ctx.Account) | Graph delegado en el proceso" -ForegroundColor Green
}

function Get-SC500GraphCollection {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Uri,[ValidateRange(1,100)][int]$MaxPages=20)
    $next = $Uri
    $pageCount=0
    do {
        $parsed = [uri]$next
        if ($parsed.Scheme -ne 'https' -or $parsed.Host -ne 'graph.microsoft.com' -or $parsed.AbsolutePath -notlike '/v1.0/*') {
            throw 'Consulta rechazada: solo Graph v1.0 HTTPS.'
        }
        $page = Invoke-MgGraphRequest -Method GET -Uri $next -OutputType PSObject -ErrorAction Stop
        if ($null -eq $page.PSObject.Properties['value']) { throw 'Graph no devolvió una colección esperada.' }
        foreach ($row in @($page.value)) { if ($null -ne $row) { $row } }
        $next = $page.'@odata.nextLink'
        $pageCount++
        if ($next -and $pageCount -ge $MaxPages) {
            Write-Warning "Se alcanzó el límite de $MaxPages páginas. Resultados parciales; no interpretes ausencia como inexistencia."
            break
        }
    } while ($next)
}
function Show-SC500MctLicenses {
    [CmdletBinding()]
    param([string]$TestUser,[string]$ExpectedAccount,[switch]$AllServicePlans)
    $skus = @(Get-SC500GraphCollection -Uri 'https://graph.microsoft.com/v1.0/subscribedSkus')
    if (-not $skus.Count) {
        Write-Warning 'Graph no devolvió SKUs comerciales. Comprueba Billing > Your products y la vigencia del beneficio.'
    } else {
        Write-Host '=== SKUs del tenant (no equivalen a licencias asignadas a un usuario) ===' -ForegroundColor Cyan
        $skus | Select-Object skuPartNumber,capabilityStatus,
            @{N='Habilitadas';E={$_.prepaidUnits.enabled}},
            @{N='Asignadas';E={$_.consumedUnits}},
            @{N='Disponibles';E={[int]$_.prepaidUnits.enabled-[int]$_.consumedUnits}} |
            Format-Table -AutoSize
        $plans = foreach($sku in $skus) {
            foreach($plan in @($sku.servicePlans)) {
                if($null -ne $plan) { [pscustomobject]@{SKU=$sku.skuPartNumber;Plan=$plan.servicePlanName;Status=$plan.provisioningStatus} }
            }
        }
        Write-Host '=== Planes de servicio relacionados (codificados por Microsoft) ===' -ForegroundColor Cyan
        if ($AllServicePlans) { $plans | Sort-Object SKU,Plan | Format-Table -AutoSize }
        else { @($plans | Where-Object Plan -match 'AAD_PREMIUM|COPILOT|PURVIEW|M365|DEFENDER|THREAT|ATP|MDE|INTUNE|DLP|AUDIT|SHAREPOINT|AGENT|E5') | Sort-Object SKU,Plan | Format-Table -AutoSize }
        $p2=@($plans | Where-Object {$_.Plan -eq 'AAD_PREMIUM_P2' -and $_.Status -eq 'Success'})
        if ($p2.Count) { Write-Host '[OK] Se encontró AAD_PREMIUM_P2 aprovisionado en un SKU. Verifica asignación al usuario y PIM/CA en portal.' -ForegroundColor Green }
        else { Write-Warning 'No se identificó AAD_PREMIUM_P2 con estado Success. Revisa la licencia y el nombre oficial; no asumas que PIM está disponible.' }
    }
    if ($TestUser) {
        if ($TestUser -eq $ExpectedAccount) { throw 'El usuario test debe ser diferente a la cuenta de administración.' }
        if ($TestUser -notmatch '^[^\s@]+@[^\s@]+$') { throw 'UPN de prueba inválido.' }
        Write-Host "=== Licencias asignadas a la cuenta de prueba: $TestUser ===" -ForegroundColor Cyan
        $uid = [uri]::EscapeDataString($TestUser)
        try {
            $detail=@(Get-SC500GraphCollection -Uri "https://graph.microsoft.com/v1.0/users/$uid/licenseDetails")
            $detail | Select-Object skuPartNumber | Format-Table -AutoSize
            if (-not $detail.Count) { Write-Warning 'No aparecen licencias asignadas a ese usuario.' }
        } catch { Write-Warning "No se pudo leer licenseDetails del usuario test. Comprueba UPN/rol/autorización o usa Billing > Licenses. $($_.Exception.Message)" }
    } else { Write-Warning 'Sin usuario test definido: no se comprobaron asignaciones individuales.' }
    Write-Host '[PENDIENTE PORTAL] Purview DSPM, Defender XDR, Agent ID, Copilot Studio y Security Copilot no se certifican solo por SKU.' -ForegroundColor Yellow
    Write-Host 'No se provisionó capacidad, no se asignó licencia, no se creó ningún entorno.' -ForegroundColor Green
}
