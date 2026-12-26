# Demo 07.01 — Agent ID, patrocinador y ciclo de vida

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**30 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
Un agente de Finanzas necesita identidad controlada y un responsable permanente cuando el patrocinador cambia de puesto.

## Requisitos
Entra Agent ID y permisos de lectura; Graph Authentication 2.41.2 con AgentIdentity.Read.All solo si autorizado; Agent 365/Identity Governance según licencia. No crear aplicaciones Azure, otorgar permisos, activar policy On ni cambiar identidades existentes.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Relacionar identidad y blueprint (SIM)

Lee el agente ficticio, identifica Object ID, blueprint, sponsor y manager.

```powershell
& ".\lab-07\demo-01-agent-id\scripts\Get-AgentIdentityEvidence.ps1" 
```

**Ruta gráfica:** Abrir ../data/agents-case.json, sección identity.

**Resultado esperado:** Identidades y responsables diferenciados.

[Portal](https://entra.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 2. Leer identidad exacta (READ)

Entra ID → Agents → Agent identities: abre solo objeto de prueba ya existente y copia su Object ID (no ID del registry). Ejecuta GET de Agent identity si permiso ya autorizado. Si no hay identidad, no crear en este paso.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 07.01
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-07\demo-01-agent-id\scripts\Get-AgentIdentityEvidence.ps1" -Mode Read -Tenant $tenant -ObjectId $objectId
```

**Ruta gráfica:** Entra ID → Agents → Agent identities → Properties; revisar Blueprint / owners / sponsors / manager.

**Resultado esperado:** Object ID verificado; campos vacíos requieren contraste, no demuestran ausencia.

[Portal](https://entra.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 3. Revisar acceso y transferencia (PORTAL / SIM)

En el objeto de prueba examina permisos y catálogo/access package existente. Diseña solicitud limitada al recurso ficticio, con aprobación y caducidad. Ante cambio de sponsor identifica sucesor, revisión y registro; no ejecutar lifecycle workflow ni transferir patrocinador real.

**Ruta gráfica:** Entra → Identity Governance → Entitlement management → Access packages; Agents → identidad → sponsor/manager.

**Resultado esperado:** Plan de ciclo de vida con aprobación, expiración y responsable.

[Portal](https://entra.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 4. Evaluar acceso condicional (PORTAL / SIM)

Inspecciona Conditional Access y controles específicos de Agent ID disponibles. Diseña política nueva solo para identidad de prueba, con control compatible y modo Report-only; si no se puede seleccionar inequívocamente el agente, no guardar. En esta guía se hace revisión o simulación sin cambios.

**Ruta gráfica:** Entra → Conditional Access → Policies / What If (según compatibilidad del tipo de agente); Agent ID → revisar política aplicable.

**Resultado esperado:** Control propuesto y límite del simulador; no política activa.

[Portal](https://entra.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## Evaluación

**Pregunta:** ¿El propietario del registro sustituye al sponsor de la Agent identity?

**Respuesta:** No. Son entidades de gobierno distintas; verifica su ID, propietario, sponsor, manager y responsabilidad por separado.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)
