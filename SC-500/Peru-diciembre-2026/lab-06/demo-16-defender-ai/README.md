# SC-500 · Demo 16 — Monitorear seguridad de IA con Defender for Cloud

Clase 6 · 6 ene 2027 · propuesta · duración estimada 20 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** Un equipo no sabe qué modelos tienen riesgos o recomendaciones.
- **Solución:** Usar dashboard Data and AI security e investigar hallazgos reales.
- **Analogía:** Un tablero de inspección identifica puntos débiles; no garantiza que haya un incidente.
- **Arquitectura:** Inventario AI → Defender Data & AI → Recomendaciones y alertas → Plan de remediación

## Requisitos
Defender for Cloud y recursos AI autorizados; permisos Security Reader; dashboard y datos dependen de plan/ingestión.

**Costo y alcance:** Lectura sin cambios; planes Defender opcionales. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-06\demo-16-defender-ai\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 16 -Action Inspect -TenantId $tenant -SubscriptionId $subscription
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Explorar dashboard

**Qué y por qué:** Filtrar por suscripción y obtener inventario, exposición, recomendaciones.

**Ruta gráfica:** Defender for Cloud → Data and AI security dashboard → revisar cobertura, recomendaciones, recursos.

**Resultado esperado:** Identificar qué recurso y control están afectados, o registrar dashboard sin señales.

## 3. Investigar una recomendación

**Qué y por qué:** No mezclar recomendación de postura con incidente activo.

**Ruta gráfica:** Seleccionar recomendación real → affected resources → remediation steps. Security alerts → filtrar AI, solo si existen.

**Resultado esperado:** Recurso, riesgo, severidad, acción y propietario de remediación.

## 4. Validar y documentar

**Qué y por qué:** Comparar métricas después de corregir una condición aprobada; no forzar alertas.

**Ruta gráfica:** Guardar captura sin identificadores sensibles y registrar responsable/fecha. No cambiar planes ni borrar recursos.

**Resultado esperado:** Evidencia del estado actual, pendiente si evaluación asíncrona.

## Errores y corrección

- **No hay dashboard**: Revisar región, permisos y plan; consultar caso guiado oficial.
- **No hay alertas**: No significa ausencia de riesgo. Anotar estado y revisar recomendaciones.

## Fuente oficial
- [Monitor AI Security with Defender for Cloud – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
