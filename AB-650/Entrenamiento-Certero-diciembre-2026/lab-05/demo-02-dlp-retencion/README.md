# Demo 05.02 — DLP, retención y DSPM

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**35 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
Una referencia ficticia sale del proceso de Finanzas; hay que identificar pérdida potencial y retener documentación sin activar bloqueo global.

## Requisitos
SIT de 05.01 si fue creado; sitio de prueba, cuenta no administradora, Purview DLP y Data Lifecycle Management habilitados. DSPM depende de licencia, roles e ingesta. No usar datos reales, no activar enforcement, no usar eliminación/record/regulatory.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Ver caso y línea base (SIM)

Identifica regla, ubicación, acción simulada y retención. El JSON está marcado sintético.

```powershell
& ".\lab-05\demo-02-dlp-retencion\scripts\Show-DlpEvidenceCase.ps1" 
```

**Ruta gráfica:** Abrir ../data/dlp-dspm-case.json.

**Resultado esperado:** Evidencia de ejemplo; no telemetría.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 2. Leer políticas existentes (READ)

Inventaría objetos con PowerShell; revisa por separado ámbito y prioridad en portal, sin modificar nada.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 05.02
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-05\scripts\Get-PurviewSnapshot.ps1" -Tenant $tenant -AdminAlias $alias -Mode Governance
```

**Ruta gráfica:** Purview → Solutions → Data Loss Prevention → Policies; Data Lifecycle Management → Label policies.

**Resultado esperado:** Línea base; falta de permisos no equivale a ausencia.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 3. Diseñar DLP en simulación (PORTAL)

Si autorizado crea AB650-L5-DLP-Test, plantilla Custom, ubicación SharePoint solo URL exacta del sitio de prueba; desmarca todas las demás. Condición SIT AB650-L5-Reference, acción de restricción de acceso como diseño, estado Run the policy in simulation mode sin policy tips. Si no permite ámbito exacto, no crear. Sube documento ficticio que coincida y otro que no; no compartir fuera.

**Ruta gráfica:** Data Loss Prevention → Policies → Create policy → Custom → Locations → SharePoint specific site → Advanced DLP rules → simulation.

**Resultado esperado:** Política en simulación; actividad/evidencia puede tardar; no se bloquea por ella.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 4. Retención sin borrado (PORTAL)

Crea AB650-L5-Retain-Test de tipo retain-only, 30 días desde creación, sin eliminación al final ni record/regulatory; publica solo a sitio de prueba si admite alcance exacto. Aplica a copia distinta de Retention-Test-Only.txt en formato Word. Registra ID y dependencia; no elimines archivos sujetos a retención ni desactives políticas existentes.

**Ruta gráfica:** Data Lifecycle Management → Retention labels → Create label → Retain items only → Publish → elegir solo sitio → librería SharePoint → Apply retention label.

**Resultado esperado:** Etiqueta visible en elemento de prueba cuando se propague; conservar si hay hold.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 5. Interpretar DSPM y cerrar (READ / SIM)

Consulta DLP simulation results y Data Security Posture Management for AI o DSPM según versión. Selecciona hallazgo del entorno de prueba, identifica propietario y permiso excesivo; si no hay datos o licencia, usa el caso local. El resultado de simulación no prueba bloqueo. Registra objetos que deberán retirarse solo tras Lab 7 y si no hay retención/hold.

```powershell
& ".\lab-05\demo-02-dlp-retencion\scripts\Show-DlpEvidenceCase.ps1" -ShowAnswers
```

**Ruta gráfica:** Data Loss Prevention → Policies → Simulation → View results; DSPM → Recommendations / assessments.

**Resultado esperado:** Decisión justificada, distinguiendo real, pendiente y simulado.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## Evaluación

**Pregunta:** ¿Una coincidencia en simulación DLP prueba que el archivo quedó bloqueado y retenido?

**Respuesta:** No. Simulación no bloquea, retención es independiente; comprueba el estado y la evidencia de ambos.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)
