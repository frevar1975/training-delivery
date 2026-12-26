# Demo 04.04 – Investigación de incidentes y campaña de capacitación

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

Duración: **20 minutos**. Modalidad: **Simulación + portal**. Preparada; no validada integralmente contra el tenant real.

## Problema y objetivo
Un correo sospechoso y un inicio de sesión inusual producen dos señales. Un analista debe separar evidencia de hipótesis y proponer capacitación.

## Requisitos
Caso local sin licencias ni conexión. Para inspección en Defender/Entra, acceso autorizado; Attack Simulation Training normalmente requiere Defender for Office 365 Plan 2/E5 y rol compatible. No generar actividad maliciosa, no enviar mensajes ni lanzar campañas.

## Inicio
Desde la raíz del curso, en Windows PowerShell 5.1 x64, ejecuta:

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.04
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
$tenant = Read-Host 'Dominio autorizado .onmicrosoft.com'
```

Abre el índice único y usa los comandos desde la raíz del curso. Nunca publiques contraseñas, identificadores de actividad real ni archivos de estado.

## 1. Leer caso ficticio (SIM)

Ejecuta el caso local. Los eventos se etiquetan SINTÉTICOS: no pertenecen a un tenant, no se generó correo real y la cuenta usa example.invalid.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.04
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
& ".\lab-04\demo-04-investigacion\scripts\Show-InvestigationCase.ps1"
```

**Alternativa gráfica:** Como alternativa abre data/case-finance.json y reconstruye la cronología en una pizarra.

**Resultado esperado:** Cuatro eventos ordenados sin confundir señal con compromiso.

[Portal](https://security.microsoft.com/) · [Documentación](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)

## 2. Inspección del portal (lectura) (READ)

Muestra el flujo real de alertas e investigación. Si el tenant nuevo no tiene eventos, muestra dónde consultar y vuelve al caso ficticio. No atribuyas la muestra al tenant ni investigues cuentas reales innecesariamente.

**Alternativa gráfica:** Defender → Incidents & alerts → Incidents o Alerts; Email & collaboration → Explorer (si licenciado). Entra → Monitoring & health → Sign-in logs (si autorizado).

**Resultado esperado:** Navegación real; evidencia real solo si se observó y con datos de prueba autorizados.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/preset-security-policies)

## 3. Debate de causa y respuesta (SIM)

Pregunta qué disposición del mensaje se confirma, si un inicio inusual demuestra compromiso, y qué faltaría verificar. Muestra respuestas al final. Propón capacitación y revisión de reglas, sin declarar incidente confirmado.

```powershell
& ".\lab-04\demo-04-investigacion\scripts\Show-InvestigationCase.ps1" -ShowAnswers
```

**Alternativa gráfica:** Discusión en grupo usando la línea temporal; no requiere acceso al portal.

**Resultado esperado:** Conclusión prudente: señal, hipótesis, evidencia faltante y acción proporcionada.

[Portal](https://security.microsoft.com/) · [Documentación](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)

## 4. Preparar campaña de capacitación sin enviar (PORTAL)

Solo si Training está disponible y autorizado: Create new, nombre AB650-L4-Training-DRAFT; elige exclusivamente usuarios de laboratorio, un módulo educativo y Save and close. No hagas Launch, Submit, Schedule ni envío. Si la licencia no lo permite, redacta el plan local con tema, destinatarios ficticios y objetivo.

**Alternativa gráfica:** Defender → Email & collaboration → Attack simulation training → Training tab → Create new → Save and close. Comprueba Status = Draft.

**Resultado esperado:** Borrador únicamente, o plan simulado. Ninguna notificación enviada.

[Portal](https://security.microsoft.com/attacksimulator?viewid=trainingcampaign) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/attack-simulation-training-training-campaigns)

## 5. Cierre (PORTAL)

Anota si el caso fue simulado y si se creó borrador; retira únicamente el borrador propio si el curso no lo reutilizará y si el portal lo permite. Nunca lances una campaña para validar.

**Alternativa gráfica:** Attack simulation training → Training → localizar solo AB650-L4-Training-DRAFT por nombre y estado Draft.

**Resultado esperado:** Sin envíos; decisión de conservar o retirar borrador documentada.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/attack-simulation-training-training-campaigns)

## Evaluación

**Pregunta:** ¿Es suficiente correlacionar dos alertas para afirmar un compromiso?

**Respuesta:** No. La correlación orienta una investigación; faltan evidencia temporal, identidad, alcance y resultado de actividad. La muestra no equivale a telemetría real.

[Laboratorio oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)
