# SC-500 · Demo 21 — Microsoft Sentinel: recolección y automatización

Clase 8 · 13 ene 2027 · propuesta · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** El equipo SOC recibe señales dispersas y no puede clasificarlas.
- **Solución:** Conectar fuentes autorizadas, verificar KQL y automatizar con playbook de prueba.
- **Analogía:** El centro de control reúne alarmas antes de enviar al responsable.
- **Arquitectura:** Azure Activity / Defender XDR → Sentinel / LAW → KQL / incidente → Automation rule / Playbook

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

## 1. Inspeccionar recursos y contexto

**Qué y por qué:** Solo lectura en la suscripción seleccionada; identifica exclusivamente recursos de laboratorio.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 21 -Action Inspect -TenantId $tenant -SubscriptionId $subscription
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Conectar fuentes

**Qué y por qué:** Conectar Azure Activity al workspace de demo y Defender XDR si autorizado. No redirigir conectores productivos ni duplicar ingestión.

**Ruta gráfica:** Microsoft Sentinel (portal Defender/Azure según experiencia) → Data connectors → Azure Activity y Defender XDR → conectar conforme a instrucciones del conector.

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
