# SC-500 · Demo 07 — Soft Delete y Purge Protection

Clase 2 · 16 dic 2026 · duración estimada 30 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una eliminación accidental puede destruir una credencial crítica.
- **Solución:** Recuperar secreto eliminado y distinguir retención de protección contra purga.
- **Analogía:** La papelera permite recuperar; el candado impide vaciarla antes de plazo.
- **Arquitectura:** Secreto activo → Soft deleted → Recover → Purge protection

![Arquitectura de práctica — Key Vault: recuperación y protección de borrado](../../arquitecturas/demo-07.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-07.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Vault de demo con RBAC; no purgar ni activar protección irreversible sin autorización.

**Costo y alcance:** No se habilita purge protection automáticamente. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-02\demo-07-key-vault-soft-delete\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Abre una consola PowerShell 7 dedicada a Azure. Completa el inicio de sesión y comprueba el contexto antes de pegar los bloques:
```powershell
$tenantAzure = Read-Host 'Tenant ID de la suscripción Azure (GUID)'
$subscriptionAzure = Read-Host 'Subscription ID Azure actual (GUID)'
az login --tenant $tenantAzure
# Espera hasta terminar el selector y recuperar el prompt.
az account set --subscription $subscriptionAzure
& .\Test-DemoRequisitos.ps1 -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
$testUserAzure = Read-Host 'UPN usuario de prueba del directorio Azure (obligatorio para Demo 01, opcional en otros demos)'
```

## 1. Inspeccionar el entorno

**Qué y por qué:** Comprueba el contexto; no crea nada.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear almacén RBAC

**Qué y por qué:** Crear la caja fuerte no equivale a permiso de datos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Key Vaults → Create → Azure RBAC.

**Resultado esperado:** Vault con enableRbacAuthorization true.

## 3. Conceder permiso de datos al instructor

**Qué y por qué:** Secrets Officer limitado a la bóveda de la demo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Grant -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Vault → IAM → Add role assignment → Key Vault Secrets Officer.

**Resultado esperado:** Rol directo en esta bóveda; esperar propagación.

## 4. Guardar un secreto ficticio

**Qué y por qué:** Usar un valor que no es credencial; solo mostrar ID.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Seed -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Key Vault → Secrets → Generate/import → demo-secret.

**Resultado esperado:** URI y versión, no el secreto.

## 5. Eliminar el secreto ficticio

**Qué y por qué:** Se elimina solamente demo-secret de esta bóveda.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action DeleteSecret -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Vault → Secrets → demo-secret → Delete.

**Resultado esperado:** Visible en lista de eliminados; puede tardar.

## 6. Recuperar el secreto

**Qué y por qué:** La retención conserva la posibilidad de recuperar.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Recover -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Vault → Secrets → Manage deleted secrets → Recover.

**Resultado esperado:** Recovery solicitado; esperar hasta mostrar metadata activa.

## 7. Verificar recuperación y protección

**Qué y por qué:** Comprobar metadata y propiedades del vault sin mostrar el valor.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Validate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Vault → Properties y Secrets; explicar que activar purge protection es irreversible.

**Resultado esperado:** Secreto activo; plazo de retención y purge protection visibles.

## 8. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 07 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **ObjectIsDeletedButRecoverable**: Recuperar el secreto propio antes de Seed; no purgar.
- **Recovery en proceso**: Esperar y repetir Validate; no crear otra versión.

## Fuente oficial
- [Key Vault (1B) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-07-key-vault-soft-delete/index.html)
