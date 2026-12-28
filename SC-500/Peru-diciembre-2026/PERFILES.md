# Configuración local de tenants — SC-500 Perú

## Elegir ambos tenants, sin escribir cada vez

El servidor Python de Start-SC500.cmd lee el archivo privado:

- Windows: %LOCALAPPDATA%\SC500-Peru\profiles.json
- Otros sistemas: ~/.config/SC500-Peru/profiles.json

No se sube a Git, no se sirve el JSON completo ni se guardan contraseñas, tokens o claves. El navegador local recibe solo nombres, usuarios y GUID enmascarados. Los comandos PowerShell leen los identificadores reales desde el archivo. La consola puede seguir mostrando IDs en las evidencias de autenticación.

## 1. Inicializar (una sola vez)

Desde la carpeta SC-500/Peru-diciembre-2026. Sustituye los ejemplos con tus propios datos; no los copies al repositorio. El script también funciona en Windows PowerShell 5.1. Si no indicas OldTenantId, resuelve el GUID mediante los metadatos OpenID Connect del dominio antiguo (sin autenticación). Si falla, comprueba el GUID en Entra y usa OldTenantId.

```powershell
.\Initialize-SC500Profiles.ps1 `
    -CopilotTenantId '00000000-0000-0000-0000-000000000001' `
    -CopilotDomain 'copilot-example.onmicrosoft.com' `
    -CopilotAdmin 'admin@copilot-example.onmicrosoft.com' `
    -CopilotTestUser 'test@copilot-example.onmicrosoft.com' `
    -CopilotComparisonUser 'compare@copilot-example.onmicrosoft.com' `
    -OldDomain 'old-example.onmicrosoft.com' `
    -OldAdmin 'admin@old-example.onmicrosoft.com' `
    -OldTestUser 'test@old-example.onmicrosoft.com' `
    -OldComparisonUser 'compare@old-example.onmicrosoft.com'
```

El archivo existente se conserva salvo actualización explícita con -Force. Guarda únicamente identificadores de cuentas autorizadas. Usa los usuarios existentes y verifica licencias/roles en el tenant correcto; no asumas que ambos perfiles tienen idénticos servicios.

## 2. Ejecutar el índice

```powershell
.\Start-SC500.cmd
```

Elige TENANT COPILOT (predeterminado) o TENANT ANTIGUO. Las etiquetas de las 22 tarjetas y demos muestran el tenant requerido, no la selección de consulta: TENANT COPILOT para M365 y TENANT ANTIGUO · AZURE si el GUID del perfil Azure guardado coincide exactamente con el antiguo. Si Azure pertenece a Copilot o a otro directorio, se indica ese contexto; si falta guardar Azure, se muestra TENANT AZURE · VERIFICAR. El GUID se ve con asteriscos. El selector conserva solo el alias seleccionado en el navegador. El antiguo se puede usar en las consultas de solo lectura de Graph, pero no para los pasos de creación de objetos MCT, JWT ni cambios manuales. Vuelve a COPILOT para las prácticas.

Si el servidor anterior estaba en ejecución, reinicia desde la carpeta del curso (Windows PowerShell 5.1 o 7):

```powershell
.\Restart-SC500Server.ps1
```

El script solo detiene procesos Python cuyo comando corresponde al servidor de esta carpeta. Si no puede comprobarlo, no detiene el proceso. Mantén la nueva consola abierta y actualiza el navegador con Ctrl+F5. En otra consola, verifica el lector:

```powershell
Invoke-RestMethod 'http://127.0.0.1:8500/__sc500/status'
```

Debe mostrar service SC500, serverVersion 2, profileFileExists True y profileStatus ok. Si profileFileExists False, revisa la ruta que imprime el servidor: debe ejecutarse con la misma cuenta de Windows que creó el archivo. Con el índice abierto desde file:// el navegador no puede leer automáticamente el archivo; usa Python con Start-SC500.cmd. El formulario de configuración manual queda como alternativa.

## 3. Azure (independiente del selector de tenants)

Confirma primero la cuenta y la suscripción Azure CLI autorizadas. Después conserva ese contexto en el mismo archivo privado, sin repetir los UUID. El script no selecciona ni cambia suscripciones automáticamente.

```powershell
az account show -o table
.\Set-SC500AzureProfile.ps1
```

Si necesitas el usuario de prueba de Azure RBAC (Demo 01), guarda un UPN del directorio asociado a esa suscripción con -TestUser. No reutilices automáticamente un usuario MCT. La selección MCT/antiguo no altera el perfil Azure.

## 4. PowerShell manual desde la carpeta del curso

En PowerShell 7:

```powershell
$p = & .\Get-SC500LocalProfile.ps1 -Profile 'copilot'
.\Test-MCTTenant.ps1 -TenantId $p.tenantId -ExpectedAccount $p.admin -TestUser $p.testUser

$old = & .\Get-SC500LocalProfile.ps1 -Profile 'antiguo'
.\Test-MCTTenant.ps1 -TenantId $old.tenantId -ExpectedAccount $old.admin

```

La autenticación, el consentimiento de lectura y la disponibilidad real de servicios se siguen verificando en cada tenant; guardar un perfil no inicia sesión ni evita MFA. Si el beneficio expira, actualiza solo el archivo local (no GitHub), recarga el índice y verifica el nuevo tenant.
