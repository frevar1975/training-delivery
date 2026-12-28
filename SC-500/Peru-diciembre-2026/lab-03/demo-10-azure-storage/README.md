# SC-500 · Demo 10 — Proteger Azure Storage: SAS, firewall y Defender

Clase 3 · 21 dic 2026 · duración estimada 55 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una URL SAS válida no debe franquear una barrera de red.
- **Solución:** Control de acceso por datos, red, diagnóstico y detección.
- **Analogía:** La entrada es válida, pero el perímetro exige estar en una zona permitida.
- **Arquitectura:** Cliente autorizado → SAS de lectura → Storage firewall → StorageBlobLogs / Defender

![Arquitectura de práctica — Azure Storage: acceso, red y protección](../../arquitecturas/demo-10.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-10.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permiso para crear Storage y LAW, acceso a claves de cuenta SOLO de demo; IP pública fija del instructor. No compartir claves ni SAS. El script usa variable de entorno temporal.

**Costo y alcance:** Storage y Log Analytics cobran por uso; Defender opcional. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-03\demo-10-azure-storage\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear Storage privado por defecto y Log Analytics

**Qué y por qué:** Bloqueo de acceso anónimo, TLS 1.2, HTTPS y firewall Deny.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Storage account y Log Analytics; Networking → Selected networks. No abrir All networks.

**Resultado esperado:** Storage y LAW listados; defaultAction Deny.

## 3. Autorizar temporalmente tu IP

**Qué y por qué:** El firewall queda Deny y solo se agrega IP pública del instructor. No usar una red amplia.

**Ruta gráfica:** Storage → Networking → Manage → Add your client IP address; si IP NAT varía, verificar antes de continuar. Registrar la IP para quitarla.

**Resultado esperado:** Public network access Enabled + Selected networks; IP exacta y ninguna excepción ajena.

## 4. Agregar una subred autorizada

**Qué y por qué:** Los service endpoints permiten restringir Storage al origen VNet; no son Private Endpoint. Mantener temporalmente la IP del instructor para la línea base.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Network -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Virtual network → Service endpoints → Microsoft.Storage; Storage → Networking → Virtual networks → Add existing.

**Resultado esperado:** Subred con Microsoft.Storage y regla de red de Storage para esa subred.

## 5. Activar logs de Blob antes de probar

**Qué y por qué:** Diagnóstico a tabla específica y categorías de datos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Diagnostics -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Storage account → Monitoring → Diagnostic settings → blob → Add; destino LAW y Resource specific.

**Resultado esperado:** StorageRead/Write/Delete activos, destino LAW.

## 6. Generar SAS temporal, probar 200 y luego 403

**Qué y por qué:** El mismo token prueba dos estados; no se imprime URI ni clave. Se usa exclusivamente una cuenta de práctica y se retira la IP de prueba y conserva la subred permitida al final.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action TestFirewall -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Storage → Containers → training-data → Stored access policy → SAS read; tras prueba, Networking → Selected networks → retirar la IP del instructor, conservar VNet. Para repetir, volver a agregar únicamente la IP exacta.

**Resultado esperado:** HTTP 200 antes, HTTP 403 después. Si 200 inicial no sucede, detener antes del bloqueo.

## 7. Revocar el SAS y limitar exposición

**Qué y por qué:** La política de acceso almacenada permite revocar el SAS. Desde cliente de red autorizado (o volver a autorizar brevemente IP exacta), elimina únicamente la política read-* creada para esta prueba y retira de nuevo la IP.

**Ruta gráfica:** Storage → Containers → training-data → Access policy → elimina política propia; Networking → retirar IP de prueba. No revelar URL SAS.

**Resultado esperado:** SAS expirado o revocado; firewall sigue Deny y VNet permitida.

## 8. Defender for Storage

**Qué y por qué:** Revisar el plan por cuenta y capacidades; habilitar malware scanning y sensitive data discovery solo si el alcance/costo está autorizado. No usar archivos maliciosos.

**Ruta gráfica:** Storage → Security + networking → Microsoft Defender for Cloud; configurar por cuenta si disponible, tope de GB y costo; revisar estado.

**Resultado esperado:** Estado visible; un archivo normal no genera una alerta de malware.

## 9. Consultar acceso rechazado

**Qué y por qué:** Ejecutar en Logs, no pegar en PowerShell. La tabla tarda en aparecer.

**Ejecutar exclusivamente en KQL**

```kusto
StorageBlobLogs
| where TimeGenerated > ago(24h)
| where tostring(StatusCode) == "403"
| project TimeGenerated, AccountName, OperationName, StatusCode, AuthenticationType, CallerIpAddress
| order by TimeGenerated desc
```

**Ruta gráfica:** Log Analytics → law-sc500-storage → Logs → Last 24 hours.

**Resultado esperado:** Solicitudes 403 con operación, autenticación e IP; sin mostrar SAS ni URI.

## 10. Comprobar postura final

**Qué y por qué:** Firewall permanece Deny con VNet autorizada; no confundir red pública seleccionada con acceso anónimo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Validate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Storage → Configuration y Networking.

**Resultado esperado:** HTTPS, TLS1_2, blob anónimo false, defaultAction Deny y cero IP de instructor.

## 11. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 10 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **403 inicial**: Verifica IP exacta, acceso público Selected networks y rol para claves; no desactives firewall permanentemente.
- **StorageBlobLogs ausente**: Diagnóstico Blob específico, genera solicitudes después de activarlo, espera ingestión.
- **Defender no muestra hallazgo**: No hay detección garantizada; validar configuración, no inventar alertas.
- **SAS / política no disponible**: Espera propagación. Si se repite mucho, existen hasta 5 políticas por container; elimina políticas de demo vencidas desde red autorizada.

## Fuente oficial
- [Secure Azure Storage (2A) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../clase-03-seguridad-datos/index.html#storage)
