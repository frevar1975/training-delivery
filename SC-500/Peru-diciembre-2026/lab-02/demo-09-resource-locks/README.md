# SC-500 · Demo 09 — Resource Locks: CanNotDelete / ReadOnly

Clase 2 · 16 dic 2026 · duración estimada 25 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Un equipo necesita editar etiquetas sin borrar el NSG por accidente.
- **Solución:** Comparar bloqueo de eliminación y bloqueo de solo lectura.
- **Analogía:** Se puede escribir en una carpeta protegida contra borrado, pero no si es de solo lectura.
- **Arquitectura:** NSG aislado → CanNotDelete → ReadOnly → Retirar bloqueo

![Arquitectura de práctica — Resource Locks: proteger el plano de control](../../arquitecturas/demo-09.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-09.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permiso para crear NSG y administrar locks; no utilizar NSG conectado a red.

**Costo y alcance:** NSG sin dependencia ni costo directo. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-02\demo-09-resource-locks\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear NSG descartable y lock CanNotDelete

**Qué y por qué:** El lock se aplica solo al NSG de práctica.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** RG → NSG nuevo → Locks → Add Delete.

**Resultado esperado:** NSG con CentroCosto y lock CanNotDelete.

## 3. Intentar eliminar y después editar

**Qué y por qué:** Verifica lock exacto y NSG sin asociaciones antes del DELETE.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action TestDelete -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** NSG → Locks, comprueba lock; intento Delete; Tags → Fase=Revisado.

**Resultado esperado:** ScopeLocked al eliminar; actualización de Fase permitida.

## 4. Agregar ReadOnly y probar escritura

**Qué y por qué:** El bloqueo más restrictivo prevalece.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action ReadOnly -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** NSG → Locks → Add Read-only; intentar editar Tags.

**Resultado esperado:** ScopeLocked en actualización y Fase sigue Revisado.

## 5. Retirar solo ReadOnly

**Qué y por qué:** CanNotDelete permanece; vuelve a editar etiqueta.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action Remediate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** NSG → Locks → borrar solo sc500-read; Tags → editar.

**Resultado esperado:** Fase=Aprobado y lock de eliminación visible.

## 6. Quitar locks propios y limpiar

**Qué y por qué:** Eliminar exclusivamente locks creados por esta demo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 09 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** NSG → Locks → eliminar sc500-read y sc500-delete propios, si existen; borrar RG marcado.

**Resultado esperado:** Grupo en eliminación, sin retirar locks ajenos.

## Errores y corrección

- **AuthorizationFailed**: Falta autorización de ARM; lock no sustituye RBAC.
- **RequestDisallowedByPolicy**: Otra política bloquea; confirmar CentroCosto.
- **ScopeLocked al limpiar**: Inspeccionar locks propios e heredados; no eliminar protección ajena.

## Fuente oficial
- [Gobierno y RBAC (1C) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-09-resource-locks/index.html)
