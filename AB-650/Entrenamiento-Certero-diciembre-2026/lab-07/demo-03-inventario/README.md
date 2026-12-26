# Demo 07.03 — Agent 365: inventario, propiedad y riesgo

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**15 minutos · Simulación + portal.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
El comité necesita identificar agentes sin responsable y evitar interpretar ausencia de telemetría como cero uso.

## Requisitos
Agent 365/Agent Map disponible según licencia y roles. Solo lectura/decisión; no cambiar propiedad ni bloquear activos ajenos. Caso de ejemplo local.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Examinar inventario de práctica (SIM)

Lee registros e identifica los que carecen de owner según campo, no por nombre. Contrasta propietario de registro con identidad Entra.

```powershell
& ".\lab-07\demo-03-inventario\scripts\Inspect-AgentInventory.ps1" 
```

**Ruta gráfica:** Abrir ../data/agents-case.json, inventory.

**Resultado esperado:** IDs y riesgos clasificados; desconocido se conserva como tal.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 2. Navegar Agent Map y Registry (READ)

Localiza Agent Map/Agent Registry, filtra por propietario/estado y abre un registro de prueba. Verifica owner, publisher, permisos y señales de riesgo; no editar. Si vista no disponible, usa caso.

**Ruta gráfica:** Microsoft 365 admin center → Agents → Agent Map / Registry → detalles del agente.

**Resultado esperado:** Inventario observado o pendiente, no se infiere owner por etiqueta/nombre.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 3. Decidir remediación (SIM)

Propón responsable verificable, validación con área dueña y revisión de permisos/actividad. Solo una futura intervención autorizada corregiría agente propio; no bloquear ni borrar agentes reales.

```powershell
& ".\lab-07\demo-03-inventario\scripts\Inspect-AgentInventory.ps1" -ShowAnswers
```

**Ruta gráfica:** Pizarra: ID → evidencia → owner propuesto → acción → revisión.

**Resultado esperado:** Plan priorizado y explícito sobre incertidumbre.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## Evaluación

**Pregunta:** ¿Una sesión pendiente significa cero actividad?

**Respuesta:** No. Pendiente/no disponible significa desconocido. Verifica latencia, cobertura y estado de ingesta.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)
