# SC-500 · Demo 21 — Microsoft Sentinel: recolección y automatización

Clase 8 · 13 ene 2027 · propuesta · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

**Aplicación a este demo:** Sentinel y Azure Activity se mantienen en Azure. No conectar Defender XDR del MCT a un workspace Azure de otro directorio ni reenviar datos entre tenants; solo conectar fuentes autorizadas compatibles del mismo contexto.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** El equipo SOC recibe señales dispersas y no puede clasificarlas.
- **Solución:** Conectar fuentes autorizadas, verificar KQL y automatizar con playbook de prueba.
- **Analogía:** El centro de control reúne alarmas antes de enviar al responsable.
- **Arquitectura:** Azure Activity / Defender XDR → Sentinel / LAW → KQL / incidente → Automation rule / Playbook

![Arquitectura de práctica — Sentinel: ingestión, investigación y automatización](../../arquitecturas/demo-21.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-21.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Workspace Sentinel dedicado o proveedor, permisos Sentinel Contributor y Logic App según tarea; conectores Defender XDR autorizados. Ingestión y playbooks pueden facturar.

**Costo y alcance:** Ingestión y ejecución Logic Apps pueden cobrar; evitar habilitar en producción. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-08\demo-21-sentinel\index.html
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

## 1. Inspeccionar recursos y contexto

**Qué y por qué:** Solo lectura en la suscripción seleccionada; identifica exclusivamente recursos de laboratorio.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 21 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Conectar fuentes

**Qué y por qué:** Conectar Azure Activity al workspace Azure de demo; Defender XDR solo si la fuente está autorizada y es compatible con ese mismo contexto. No conectar el XDR de otro tenant. No redirigir conectores productivos ni duplicar ingestión.

**Ruta gráfica:** Microsoft Sentinel (portal Defender/Azure según experiencia) → Data connectors → Azure Activity → conectar conforme a instrucciones del conector; Defender XDR solo en el mismo contexto autorizado, nunca el MCT si es otro directorio.

**Resultado esperado:** Estado Connected y workspace correcto; eventos llegan tras retraso.

## 3. Comprobar ingestión de Azure Activity

**Qué y por qué:** Consultar primero tabla, después filtrar.

**Ejecutar exclusivamente en KQL**

```kusto
AzureActivity
| where TimeGenerated > ago(24h)
| summarize Events=count() by OperationNameValue, ActivityStatusValue
| order by Events desc
```

**Ruta gráfica:** Sentinel / Log Analytics → Logs.

**Resultado esperado:** Eventos autorizados de operaciones ARM de las últimas 24 h, o pendiente de ingestión.

## 4. Comprobar incidentes si hay datos

**Qué y por qué:** No asumir que incidentes existen ni que todas las tablas están creadas.

**Ejecutar exclusivamente en KQL**

```kusto
SecurityIncident
| where TimeGenerated > ago(24h)
| project TimeGenerated, IncidentNumber, Title, Severity, Status
| order by TimeGenerated desc
```

**Ruta gráfica:** Si tabla no existe, comprobar conector y experiencia Sentinel.

**Resultado esperado:** IncidentNumber, Title y Severity si se ingestaron incidentes.

## 5. Crear automatización limitada

**Qué y por qué:** Regla de prueba con filtro exacto para incidente de demostración y playbook benigno (añadir etiqueta/registrar); sin acciones de bloqueo o notificaciones externas.

**Ruta gráfica:** Sentinel → Automation → Create automation rule → trigger incident created/updated según lab → condiciones de prueba → playbook aprobado.

**Resultado esperado:** Regla habilitada para filtro test; ejecución de playbook en historial si existe incidente de prueba.

## 6. Cerrar y restaurar

**Qué y por qué:** Retirar la regla test y conector solo si fue creado exclusivamente para laboratorio y autorizado; mantener evidencia.

**Ruta gráfica:** Sentinel → Automation rules → deshabilitar/eliminar la regla exacta; Logic App → Run history; revisar costo y retención.

**Resultado esperado:** Playbook y regla de práctica retirados; otros conectores intactos.

## Errores y corrección

- **AzureActivity no existe**: Conector no completó ingestión; generar operación ARM inocua autorizada y esperar.
- **Playbook no visible**: Verificar permisos de Sentinel Automation Contributor sobre RG de playbook según documentación y autorización.
- **No hay incidentes**: No es fallo del conector necesariamente; comprobar datos y regla prevista.

## Fuente oficial
- [Configure Microsoft Sentinel Data Collection and Automation – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
