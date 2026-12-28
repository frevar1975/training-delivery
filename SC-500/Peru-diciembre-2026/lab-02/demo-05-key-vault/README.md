# SC-500 · Demo 05 — Guardar y recuperar un secreto

Clase 2 · 16 dic 2026 · duración estimada 25 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** El administrador de recursos no necesariamente puede acceder a secretos.
- **Solución:** Separar plano de control y plano de datos.
- **Analogía:** Instalar una caja fuerte no significa conocer la combinación.
- **Arquitectura:** Azure ARM → Vault RBAC → Secrets Officer → Secreto ficticio

![Arquitectura de práctica — Key Vault: separar control de datos](../../arquitecturas/demo-05.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-05.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permisos de creación y asignación de rol; red autorizada.

**Costo y alcance:** Almacén de bajo consumo; Defender puede agregar costo. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-02\demo-05-key-vault\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear almacén RBAC

**Qué y por qué:** Crear la caja fuerte no equivale a permiso de datos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Key Vaults → Create → Azure RBAC.

**Resultado esperado:** Vault con enableRbacAuthorization true.

## 3. Predecir el primer intento

**Qué y por qué:** Antes de Grant, intenta crear un secreto ficticio en el portal. Si ya tienes permisos heredados, no los retires para fabricar un fallo.

**Ruta gráfica:** Vault → Secrets → Generate/import con valor ficticio. Si guarda, demuestra que ya tenías autorización.

**Resultado esperado:** ForbiddenByRbac si falta setSecret; ForbiddenByFirewall es otro problema.

## 4. Conceder permiso de datos al instructor

**Qué y por qué:** Secrets Officer limitado a la bóveda de la demo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Grant -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Vault → IAM → Add role assignment → Key Vault Secrets Officer.

**Resultado esperado:** Rol directo en esta bóveda; esperar propagación.

## 5. Guardar un secreto ficticio

**Qué y por qué:** Usar un valor que no es credencial; solo mostrar ID.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Seed -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Key Vault → Secrets → Generate/import → demo-secret.

**Resultado esperado:** URI y versión, no el secreto.

## 6. Verificar el secreto sin mostrarlo

**Qué y por qué:** Leer la metadata y comprobar el permiso de datos; evitar imprimir valores.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Validate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Vault → Secrets → demo-secret → versión; no seleccionar Show secret value.

**Resultado esperado:** ID, enabled y versión válidos.

## 7. Red y Defender

**Qué y por qué:** En un vault dedicado, revisar Networking, reglas de acceso y Defender. No cambiar toda la suscripción sin aprobación.

**Ruta gráfica:** Vault → Networking; Defender for Cloud → Environment settings → Key Vault plan; solo inspección salvo autorización del costo.

**Resultado esperado:** Se distingue bloqueo de red de RBAC y estado de Defender.

## 8. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 05 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **ForbiddenByRbac**: Asignar Secrets Officer solo al vault; esperar y renovar sesión.
- **ForbiddenByFirewall**: Revisar red/origen, no ampliar a toda Internet como corrección.
- **SecretNotFound**: Inspeccionar nombres y vault correcto.

## Fuente oficial
- [Key Vault (1B) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-05-key-vault/index.html)
