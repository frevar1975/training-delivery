# Tres tenants independientes — SC-500 Perú

Archivo privado: %LOCALAPPDATA%\SC500-Peru\profiles.json (otros sistemas: ~/.config/SC500-Peru/profiles.json). Los alias del JSON no cambian, por lo que se conservan los perfiles existentes.

| Etiqueta | Alias privado | Uso |
|---|---|---|
| TENANT COPILOT MCT (nuevo) | copilot | Lab 00 + demos 03, 04, 13, 14, 20, 22 |
| TENANT ANTIGUO (AB-650) | antiguo | Conservar; consulta independiente de solo lectura |
| TENANT AZURE | azure | 20 demos Azure; tercer directorio con suscripción |

Los perfiles se leen automáticamente. No se guardan contraseñas, tokens ni claves, ni se suben IDs reales a Git. Guardar no inicia sesión ni evita MFA.

## 1. Conservar los dos perfiles M365
Si profiles.json ya existe, no vuelvas a ejecutar Initialize-SC500Profiles.ps1 con -Force. Para un equipo nuevo, ejecuta Get-Help .\Initialize-SC500Profiles.ps1 -Full y proporciona los dos dominios, cuentas y usuarios autorizados. Los nombres de parámetros existentes se conservan.

## 2. Guardar TENANT AZURE una sola vez
En Azure → Subscriptions → Overview, identifica el dominio del directorio y Subscription ID. En PowerShell, desde la carpeta del curso:

~~~powershell
$domainAzure = Read-Host 'Dominio .onmicrosoft.com del tercer directorio Azure'
$subscriptionAzure = Read-Host 'Subscription ID autorizada'
az login --tenant $domainAzure
# Espera a recuperar el prompt.
az account set --subscription $subscriptionAzure
az account show --query "{TenantId:tenantId,SubscriptionId:id,Cuenta:user.name,Nombre:name}" -o table
.\Set-SC500AzureProfile.ps1 -TenantDomain $domainAzure -SubscriptionId $subscriptionAzure -Location eastus2
~~~

El script valida la suscripción activa y la asociación del dominio con su GUID mediante los metadatos públicos de Entra; rechaza coincidencias con los otros dos tenants. No cambia ningún directorio ni transfiere suscripciones. Si quedó guardado un usuario test del tenant incorrecto, añade -ClearTestUser. Para Demo 01, identifica un usuario Azure diferente del administrador y guarda su UPN una vez:

~~~powershell
.\Set-SC500AzureProfile.ps1 -TestUser (Read-Host 'UPN de prueba del directorio Azure')
~~~

## 3. Abrir el índice
~~~powershell
.\Start-SC500.cmd
~~~

Los tres perfiles aparecen con GUID enmascarado. Cada demo selecciona automáticamente su perfil. La consulta antigua no cambia el tenant del demo. Si el archivo no puede leerse o Azure tiene conflicto, se bloquean los bloques del servidor; no se reutilizan valores anteriores del navegador.

Si el servidor estaba abierto:

~~~powershell
.\Restart-SC500Server.ps1
~~~

Mantén la consola abierta y actualiza con Ctrl+F5. Comprueba el lector:

~~~powershell
Invoke-RestMethod 'http://127.0.0.1:8500/__sc500/status'
~~~

Debe mostrar serverVersion 3, profileFileExists True y profileStatus ok. Si falta el archivo, inicia con la misma cuenta de Windows que lo creó. El modo file:// conserva la alternativa manual; para cargar el archivo privado usa Python con Start-SC500.cmd.

## 4. Comandos desde PowerShell 7
~~~powershell
# COPILOT MCT: usa perfil guardado, sin IDs.
.\Test-MCTTenant.ps1
.\Invoke-SC500MCT.ps1 -Demo 03 -Action Inspect

# AZURE: autentica y selecciona exactamente la suscripción guardada.
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
.\Invoke-SC500Demo.ps1 -Demo 01 -Action Inspect

# Demo 01: inicia otra consola PowerShell 7 para el usuario test.
.\Connect-SC500AzureProfile.ps1 -TestUser

# ANTIGUO: consulta independiente, no cambia los demos.
$old = & .\Get-SC500LocalProfile.ps1 -Profile antiguo
.\Test-MCTTenant.ps1 -TenantId $old.tenantId -ExpectedAccount $old.admin
~~~

Verifica permisos, licencias y servicios en cada tenant; si expira el beneficio o cambia la suscripción, actualiza únicamente ese perfil. No vincules datos cross-tenant sin autorización.
