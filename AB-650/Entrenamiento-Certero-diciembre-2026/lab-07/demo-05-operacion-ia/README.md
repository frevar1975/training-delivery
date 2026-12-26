# Demo 07.05 — Operación de IA: adopción, costes y Service Health

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**10 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
El supervisor debe distinguir baja adopción, consumo elevado y un problema del servicio antes de actuar.

## Requisitos
Graph Authentication 2.41.2 y ServiceHealth.Read.All para lectura opcional; roles Reports Reader/Service Support según acceso, licencia e ingesta para informes. No activar facturación ni exportar datos de personas.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Leer cuadro ficticio (SIM)

Compara usuarios activos, sessions, consumo y salud del ejemplo; distingue desconocido de cero.

```powershell
& ".\lab-07\demo-05-operacion-ia\scripts\Get-AIOperationEvidence.ps1" 
```

**Ruta gráfica:** Abrir ../data/agents-case.json, usage.

**Resultado esperado:** Hipótesis de adopción, coste y servicio separadas.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 2. Ver reportes y estado real (READ)

Consulta informes Copilot y Agent usage (período, cobertura, retraso), Cost Management solo lectura y Service Health. Opcional Graph consulta los health overviews, sin datos de usuarios.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 07.05
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-07\demo-05-operacion-ia\scripts\Get-AIOperationEvidence.ps1" -Mode ReadHealth -Tenant $tenant
```

**Ruta gráfica:** Microsoft 365 admin center → Reports → Usage → Microsoft 365 Copilot / Agents; Copilot → Cost Management; Health → Service health.

**Resultado esperado:** Estado de plataforma si permiso disponible; no inferir coste o actividad del health overview.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://learn.microsoft.com/graph/api/serviceannouncement-list-healthoverviews)

## 3. Proponer plan operativo (SIM)

Define responsable, cadencia semanal, revisión de usuarios habilitados vs activos, consumo vs presupuesto y escalamiento de incidentes. Conserva evidencias de prueba localmente; si faltan datos, solicita próxima revisión.

**Ruta gráfica:** Pizarra: métrica → fuente → período → umbral → dueño → acción.

**Resultado esperado:** Plan accionable sin facturación ni cambios globales.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## Evaluación

**Pregunta:** ¿Pocos usuarios activos y créditos altos prueban un incidente de plataforma?

**Respuesta:** No. Adopción, consumo y salud son métricas distintas; revisar período, latencia y estado del servicio por separado.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)
