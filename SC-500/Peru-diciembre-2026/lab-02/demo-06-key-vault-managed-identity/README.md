# SC-500 · Demo 06 — Key Vault con identidad administrada: 403 → 200

Clase 2 · 16 dic 2026 · duración estimada 40 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** Una aplicación necesita un secreto sin guardarlo en su código.
- **Solución:** Identidad de servicio y roles de datos en Key Vault.
- **Analogía:** La aplicación tiene una credencial propia y solo abre el casillero autorizado.
- **Arquitectura:** App Service → Managed Identity → RBAC Secrets User → Key Vault

## Requisitos
Azure CLI, rol para crear y asignar, Python 3.12 disponible en App Service; sin secretos reales.

**Costo y alcance:** B1 y Key Vault generan cargos; eliminar el grupo al terminar. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-02\demo-06-key-vault-managed-identity\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Completa el inicio de sesión antes de pegar los bloques:
```powershell
$tenant = Read-Host 'Tenant ID (GUID)'
$subscription = Read-Host 'Subscription ID (GUID)'
az login --tenant $tenant
# Espera hasta terminar el selector y recuperar el prompt.
az account set --subscription $subscription
& .\Test-DemoRequisitos.ps1 -TenantId $tenant -SubscriptionId $subscription
$testUser = Read-Host 'UPN opcional del usuario de prueba (obligatorio para demos 01 y 14)'
```

## 1. Inspeccionar el entorno

**Qué y por qué:** Comprueba el contexto; no crea nada.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Inspect -TenantId $tenant -SubscriptionId $subscription
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear Key Vault, App Service e identidad

**Qué y por qué:** Se crea infraestructura aislada; B1 factura mientras exista.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Prepare -TenantId $tenant -SubscriptionId $subscription -Apply
```

**Ruta gráfica:** Portal → Key Vault, App Service plan Linux, Web App → Identity → System assigned On.

**Resultado esperado:** Vault RBAC, Plan Linux B1 y principalId de identidad.

## 3. Crear secreto ficticio y desplegar app

**Qué y por qué:** El backend usa ManagedIdentityCredential, nunca claves ni valores impresos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Deploy -TenantId $tenant -SubscriptionId $subscription -Apply
```

**Ruta gráfica:** Vault → Secrets → demo-secret. Web App → Configuration y Deployment Center. Mantener HTTPS.

**Resultado esperado:** App desplegada y secreto disponible; primera solicitud 403 solo si la identidad carece de acceso.

## 4. Probar la aplicación

**Qué y por qué:** Un 403 de RBAC es diferente de un error de red o un 500 de la aplicación.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Probe -TenantId $tenant -SubscriptionId $subscription
```

**Ruta gráfica:** Web App → Overview → Default domain; inspeccionar solo status JSON.

**Resultado esperado:** 403 DENIED antes del rol, 200 SUCCESS después. No asumir éxito si 500.

## 5. Autorizar a la identidad administrada

**Qué y por qué:** Secrets User permite lectura, no administración de secretos ni de roles.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Grant -TenantId $tenant -SubscriptionId $subscription -Apply
```

**Ruta gráfica:** Vault → IAM → Key Vault Secrets User → Managed identity → Web App.

**Resultado esperado:** Rol directo limitado al vault; repetir Probe después de propagación.

## 6. Restablecer la denegación

**Qué y por qué:** Retirar solo la asignación directa del ejercicio.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Revoke -TenantId $tenant -SubscriptionId $subscription -Apply
```

**Ruta gráfica:** Vault → IAM → Role assignments → retirar solo Secrets User de la identidad de demo.

**Resultado esperado:** Tras propagación Probe vuelve a 403; si sigue 200, revisar herencia.

## 7. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 06 -Action Cleanup -TenantId $tenant -SubscriptionId $subscription -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **403 persiste**: Revisar identidad, rol, alcance y firewall; esperar propagación.
- **500 / 503**: Revisar Log stream, runtime, Gunicorn y despliegue; no asignar Owner.
- **VaultAlreadyExists / ObjectIsDeleted**: Nombre global o soft delete; revisar vault eliminado y recuperar únicamente el propio.

## Fuente oficial
- [Key Vault (1B) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-06-key-vault-managed-identity/index.html)
