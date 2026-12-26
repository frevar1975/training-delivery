# Demo 06.01 — Preparación y piloto de Microsoft 365 Copilot

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**10 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
La dirección quiere desplegar Copilot para Finanzas; una licencia no garantiza que los archivos correctos sean accesibles.

## Requisitos
Graph Authentication 2.41.2 para lectura; cuenta autorizada y usuario de prueba con licencia Copilot solo si ya asignada. Acceso SharePoint y Microsoft 365; no asignar licencias desde los scripts.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Comparar tres perfiles (SIM)

Identifica quién tiene licencia, permiso de archivo y preparación; decide candidato para piloto.

```powershell
& ".\lab-06\demo-01-readiness\scripts\Get-CopilotReadiness.ps1" 
```

**Ruta gráfica:** Abrir ../data/copilot-readiness.json.

**Resultado esperado:** Distingue licencia y acceso.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## 2. Revisar readiness y licencias (READ)

Abre reporte de preparación y utiliza Graph para confirmar service plans del usuario exacto y SKU del tenant; no asigna ni modifica licencias.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 06.01
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-06\demo-01-readiness\scripts\Get-CopilotReadiness.ps1" -Mode Read -Tenant $tenant -TestAlias $alias
```

**Ruta gráfica:** Microsoft 365 admin center → Copilot → Settings / Setup o Reports → Usage → Microsoft 365 Copilot; Users → Active users → Licenses and apps.

**Resultado esperado:** Licencia/plan comprobado individualmente; no confundir disponibilidad con asignación.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## 3. Validar permisos y cita (PORTAL)

En el sitio de prueba de Finanzas revisa Check Permissions de los dos perfiles. Propón grupo piloto AB650-Copilot-Pilot (no crear ni asignar automáticamente). En sesión aislada del usuario ya autorizado y licenciado, pregunta por referencia ficticia del documento, abre cita y verifica fuente. Si no hay persona licenciada, usa matriz; no usar admin como prueba.

**Ruta gráfica:** SharePoint → Site permissions → Advanced permissions → Check Permissions; Copilot Chat → Work, si disponible.

**Resultado esperado:** Cita real del archivo solo si se observó; licencia y acceso se documentan separadamente.

[Portal](https://m365.cloud.microsoft/chat) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## Evaluación

**Pregunta:** ¿Un usuario con licencia Copilot puede leer documentos que no tenía permiso para abrir?

**Respuesta:** No por estar licenciado. Copilot usa permisos efectivos de contenido y políticas; una respuesta sin cita no prueba acceso.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)
