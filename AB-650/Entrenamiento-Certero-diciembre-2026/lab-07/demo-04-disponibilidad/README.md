# Demo 07.04 — Disponibilidad, instalación, uso compartido y datos

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**10 minutos · Simulación + portal.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
Un agente aparece en la tienda para Finanzas pero eso no da acceso a sus documentos.

## Requisitos
Dos personas de laboratorio y agente conocido si existe. No publicar al tenant, permitir autoservicio global, cambiar instalación ni ACL reales; muestra matriz local.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Resolver matriz de acceso (SIM)

Predice qué perfil puede descubrir o iniciar chat y cuál puede abrir fuente; el modelo local es simplificado, no un motor de autorización.

```powershell
& ".\lab-07\demo-04-disponibilidad\scripts\Test-AgentAccessMatrix.ps1" 
```

**Ruta gráfica:** Abrir ../data/agents-case.json, access.

**Resultado esperado:** Cuatro controles diferenciados.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 2. Inspeccionar configuración real (READ)

En un agente propio y conocido revisa Availability, instalación y audiencia; compara con compartir del creador. En SharePoint revisa acceso al archivo de prueba. No cambiar valores ni realizar despliegue.

**Ruta gráfica:** Microsoft 365 admin center → Agents → Registry → agente → Availability / deployment; Copilot → Agents → Share; SharePoint → Manage access.

**Resultado esperado:** Valores observados separados; no confundir propietario, audiencia ni permiso de datos.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## 3. Contrastar matriz y evidencia (SIM)

Si ya está autorizado, abre experiencia con dos usuarios de prueba y comprueba visibilidad/cita sin ejecutar acciones facturables. Si no, compara respuestas sintéticas; no usar admin como sustituto.

```powershell
& ".\lab-07\demo-04-disponibilidad\scripts\Test-AgentAccessMatrix.ps1" -ShowAnswers
```

**Ruta gráfica:** Sesiones separadas de dos usuarios de prueba; contrastar sitio y agente.

**Resultado esperado:** Resultado en matriz con real/simulado/pendiente.

[Portal](https://m365.cloud.microsoft/chat) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)

## Evaluación

**Pregunta:** ¿Preinstalar un agente otorga por sí solo acceso a una biblioteca?

**Respuesta:** No. La instalación hace accesible la experiencia; el permiso efectivo del archivo sigue siendo un control independiente.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/07-govern-agents-operate-ai.html)
