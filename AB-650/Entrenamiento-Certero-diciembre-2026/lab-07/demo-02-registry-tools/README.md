# Demo 07.02 — Agent Registry, solicitudes y herramientas

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**20 minutos · Simulación + portal.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
Los creadores solicitan agentes y herramientas MCP; gobierno necesita separar aprobación de disponibilidad y consentimiento.

## Requisitos
Centro admin Microsoft 365 Agent Registry/Agent 365 según licencia y roles. No aprobar herramientas, otorgar consentimiento, instalar o desplegar de forma global. Si no hay datos usar caso ficticio.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Clasificar solicitudes (SIM)

Examina estados, audiencia, permisos y herramientas solicitadas. Discute qué aprobar, rechazar o devolver; no hagas clic en Approve.

```powershell
& ".\lab-07\demo-02-registry-tools\scripts\Show-RegistryDecisions.ps1" 
```

**Ruta gráfica:** Abrir ../data/agents-case.json secciones requests y tools.

**Resultado esperado:** Decisiones razonadas para cada solicitud.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 2. Revisar Registry y herramientas (READ)

Filtra agentes pendientes y abre detalles del agente de prueba: publicador, fuente, permisos, datos, propietario y herramientas. Consulta solicitudes de herramientas por separado; no otorgar aprobación/consentimiento de MCP.

**Ruta gráfica:** Microsoft 365 admin center → Agents → Registry → Requests; Agents → Tools / tool requests (según disponibilidad).

**Resultado esperado:** Solicitud y permiso/consentimiento identificados de forma separada.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 3. Diseñar publicación restringida (PORTAL / SIM)

Para agente de Finanzas de prueba ya existente y sin permisos nuevos, propone disponibilidad solo al grupo piloto y sin preinstall. Si el tenant no deja acotar exactamente, no publicar. En esta guía simula aprobación y maker sharing a un único test, sin realizar despliegue.

**Ruta gráfica:** Registry → agente → Availability; Copilot → Agents → agente propio → Share (inspección, no enviar).

**Resultado esperado:** Disponibilidad propuesta, sin cambios ni uso facturable.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 4. Revelar decisiones y cierre (SIM)

Compara respuestas y explica flujo de nueva solicitud si cambia permiso de herramienta o audiencia.

```powershell
& ".\lab-07\demo-02-registry-tools\scripts\Show-RegistryDecisions.ps1" -ShowAnswers
```

**Ruta gráfica:** Debate instructor/alumnos.

**Resultado esperado:** Registro de decisión auditable; no se aprobó ni concedió nada.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## Evaluación

**Pregunta:** ¿Aprobar una herramienta es lo mismo que otorgar permisos o instalar el agente?

**Respuesta:** No. Aprobación de herramienta, consentimiento, publicación, instalación y permisos del origen son decisiones distintas.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)
