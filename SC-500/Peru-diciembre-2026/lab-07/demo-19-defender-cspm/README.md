# SC-500 · Demo 19 — Defender CSPM: postura, cumplimiento y rutas de ataque

Clase 7 · 11 ene 2027 · propuesta · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** Recursos aislados parecen seguros, pero en conjunto permiten una ruta de ataque.
- **Solución:** Priorizar recomendaciones, cumplimiento, secretos y attack paths.
- **Analogía:** Un mapa de riesgos permite priorizar los caminos, no solo contar puertas.
- **Arquitectura:** Inventario → Secure score / Compliance → Attack paths → Gobernanza

## Requisitos
Defender for Cloud, permisos Security Reader; Defender CSPM de pago para ciertas funciones. No activar planes automáticamente.

**Costo y alcance:** Lectura; Defender CSPM de pago solo con autorización. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-07\demo-19-defender-cspm\index.html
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

## 1. Consultar planes y recomendaciones

**Qué y por qué:** Leer planes vigentes, sin cambiar tier.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 19 -Action Inspect -TenantId $tenant -SubscriptionId $subscription
```

**Ruta gráfica:** Defender for Cloud → Environment settings / Recommendations.

**Resultado esperado:** Estado de planes y evaluaciones disponibles.

## 2. Secure Score y cumplimiento

**Qué y por qué:** Filtrar por suscripción; distinguir score, estándar y evidencia de control.

**Ruta gráfica:** Defender for Cloud → Secure score → Recommendations / Regulatory compliance.

**Resultado esperado:** Seleccionar una recomendación y control, registrar riesgo/estado.

## 3. Attack paths y secret scanning

**Qué y por qué:** Inspeccionar rutas/hallazgos existentes sin abrir secretos ni simular ataques.

**Ruta gráfica:** Defender for Cloud → Attack path analysis / Cloud security explorer / Recommendations. Revisar hallazgos de secretos sin revelar valores.

**Resultado esperado:** Ruta muestra activo expuesto y objetivo; priorización por impacto, o anotar ausencia de datos.

## 4. Gobernanza y remediación

**Qué y por qué:** Asignar responsable/fecha a una recomendación real, solo con autorización.

**Ruta gráfica:** Recommendations → seleccionar recomendación → Assign owner (si disponible); guardar evidencia y validar re-evaluación.

**Resultado esperado:** Owner y fecha registradas o propuesta documentada; no descartar hallazgo sin justificación.

## Errores y corrección

- **No hay attack paths**: Puede no existir licencia o datos; no inventar rutas.
- **Score no cambia**: Evaluación asíncrona; revisar alcance y evidencia.
- **403**: Security Reader o rol autorizado, sin elevar automáticamente.

## Fuente oficial
- [Explore Defender for Cloud Security Posture and CSPM – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
