# SC-500 · Demo 12 — Red: hub-spoke, ASG, NSG, Private Link y Network Watcher

Clase 4 · 28 dic 2026 · duración estimada 65 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una VM de IA y su almacenamiento no deben quedar expuestos a Internet.
- **Solución:** Segmentar red, reglas por función, validar flujos y dar IP privada a Storage.
- **Analogía:** Dos edificios conectados con puertas por rol y corredor privado.
- **Arquitectura:** Hub ↔ Spoke → ASG / NSG → VM sin IP pública → Storage Private Endpoint

![Arquitectura de práctica — Hub-spoke, segmentación y Private Link](../../arquitecturas/demo-12.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-12.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Azure CLI y permisos red/compute; cuota VM y región; clave SSH pública existente (id_ed25519.pub o id_rsa.pub). Azure Firewall se explica sin desplegar por costo.

**Costo y alcance:** VM, Private Endpoint y Storage facturan; Azure Firewall no se despliega. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-04\demo-12-network-security\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear topología y VM sin IP pública

**Qué y por qué:** Hub y spoke emparejados; VM Ubuntu con NIC sin IP pública. Se usa clave SSH local, sin password.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Virtual networks y Peerings → VM con NIC sin IP pública y Storage.

**Resultado esperado:** Dos peerings Connected, NIC y VM privadas; Storage creado con Deny.

## 3. Aplicar ASG y reglas NSG

**Qué y por qué:** ASG identifica función de VM; prioridades 100 y 200 prevalecen sobre reglas default.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action ApplyNSG -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → ASG, NIC → Application security groups; NSG → Inbound security rules; asociar NSG a workload-subnet.

**Resultado esperado:** DenyInboundRDP desde Internet, AllowInboundHTTPS desde VirtualNetwork.

## 4. Crear Private Endpoint idempotente

**Qué y por qué:** Ruta privada Blob; reutilizar zona, link, PE y grupo DNS para evitar PreconditionFailed. No cerrar red antes de aprobación.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action PrivateLink -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Storage → Networking → Private endpoint; zona privatelink.blob.core.windows.net, link a Spoke.

**Resultado esperado:** Endpoint Approved, zone group existente, public access Disabled.

## 5. Validar IP flow verify

**Qué y por qué:** Simula decisiones de NSG; no demuestra que el puerto 443 tenga aplicación escuchando.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action Validate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Network Watcher → IP flow verify → VM, TCP Inbound, IP privada y remota de prueba.

**Resultado esperado:** 3389 Deny por regla RDP; 443 Allow por regla HTTPS desde VNet.

## 6. Explicar Azure Firewall y UDR

**Qué y por qué:** En un despliegue real el hub centraliza salida y registra tráfico. En esta adaptación no desplegar ni activar cargos.

**Ruta gráfica:** Mostrar diagrama: spoke → UDR 0.0.0.0/0 → firewall hub → destinos permitidos. En lab oficial preaprovisionado seguir ruta de firewall si autorizado.

**Resultado esperado:** Distinguir filtrado NSG de firewall y UDR; no afirmar que tráfico pasó por firewall inexistente.

## 7. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 12 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **PreconditionFailed / conflicto DNS**: Inspeccionar zona, vínculo, PE/grupo DNS; el script reutiliza nombres exactos.
- **VMSizeNotAvailable / quota**: Cambiar región/tamaño autorizado, mantener recursos principales juntos; no crear otra VM sin limpiar.
- **IP flow verify no disponible**: Confirmar Network Watcher de región, VM en ejecución y permisos; usar portal.
- **PE Pending**: Aprobar conexión, verificar DNS privado antes de cerrar red.

## Fuente oficial
- [Network Security Controls (2C) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../clase-03-seguridad-datos/index.html#network)
