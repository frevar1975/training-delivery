# Demo 04.02 – Conditional Access en Report-only y evidencia

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

Duración: **30 minutos**. Modalidad: **Real · Report-only**. Preparada; no validada integralmente contra el tenant real.

## Problema y objetivo
Finanzas quiere exigir MFA sin bloquear usuarios por una política mal diseñada. Evalúa el impacto antes de aplicar controles.

## Requisitos
Graph Authentication 2.41.2, Entra ID P1 o P2; Conditional Access Administrator para crear/retirar, permisos de lectura de roles y logs. Cuenta interna de prueba habilitada sin roles activos/eligibles ni designación de emergencia. No se modifica ninguna política anterior ni se habilita enforcement.

## Inicio
Desde la raíz del curso, en Windows PowerShell 5.1 x64, ejecuta:

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.02
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
$tenant = Read-Host 'Dominio autorizado .onmicrosoft.com'
$alias = Read-Host 'Alias de cuenta autorizada (antes de @)'
```

Abre el índice único y usa los comandos desde la raíz del curso. Nunca publiques contraseñas, identificadores de actividad real ni archivos de estado.

## 1. Preflight y diagnóstico (READ)

Valida módulos y consulta usuario/política. Usa el alias real del test autorizado. Comprueba manualmente roles, PIM y cuenta de emergencia. No uses cuenta administrativa.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.02
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
& ".\lab-04\demo-02-acceso-condicional\scripts\Invoke-ReportOnlyPolicy.ps1" -Tenant $tenant -TestAlias $alias -Mode Inspect
```

**Alternativa gráfica:** Entra ID → Users → test user → roles; Roles and administrators / PIM. Conditional Access → Policies.

**Resultado esperado:** Usuario no administrador y ninguna política del ejercicio preexistente.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)

## 2. Crear política de prueba (WRITE)

El script crea una política nueva para un usuario explícito, todas las aplicaciones y control Require MFA exclusivamente en Report-only; exige -Apply y escribir REPORTONLY. Guarda ID local para la retirada. No ignores errores ni reintentes sin inspeccionar.

```powershell
& ".\lab-04\demo-02-acceso-condicional\scripts\Invoke-ReportOnlyPolicy.ps1" -Tenant $tenant -TestAlias $alias -Mode Create -Apply
```

**Alternativa gráfica:** Alternativa manual: Conditional Access → Policies → New policy → AB650-L4-ReportOnly-MFA-<alias>; Include solo usuario de laboratorio, Target resources All resources, Grant Require MFA, state Report-only. Guarda su Object ID. Nunca On; no edites otras políticas.

**Resultado esperado:** Estado enabledForReportingButNotEnforced y solo ID de usuario de práctica; se conserva la línea base.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)

## 3. Evaluar What If (PORTAL)

En What If selecciona exactamente el usuario de prueba, una aplicación y condiciones representativas. Repite con un usuario fuera del alcance sin iniciar sesión como él. Explica que What If es evaluación del escenario, no evidencia de un acceso real.

**Alternativa gráfica:** Entra ID → Conditional Access → What If → Inputs → Evaluate. Revisa políticas aplicables/no aplicables.

**Resultado esperado:** Test dentro del alcance; otro usuario fuera de la nueva política.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/conditional-access/what-if-tool)

## 4. Obtener evidencia de inicio (READ)

Inicia sesión InPrivate solo con la cuenta de prueba y una aplicación permitida, cumpliendo controles vigentes. Cierra sesión. Consulta Graph y el registro de inicio de sesión; espera propagación. No deshabilites otros controles ni provoques bloqueos.

```powershell
& ".\lab-04\demo-02-acceso-condicional\scripts\Invoke-ReportOnlyPolicy.ps1" -Tenant $tenant -TestAlias $alias -Mode Logs
```

**Alternativa gráfica:** Entra ID → Monitoring & health → Sign-in logs → registro del test → Report-only. Compara resultados con What If; otras políticas sí pueden bloquear.

**Resultado esperado:** Evidencia de la política específica y estado reportOnly, si llegó; resultado ausente se anota como pendiente.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/how-to-view-applied-conditional-access-policies)

## 5. Retirar la política propia (WRITE)

Usa Reset solo para el objeto creado por este script con su archivo de estado. Escribe DELETE cuando confirme el ID; nunca borra por nombre solo. Si usaste portal, retira manualmente solo el ID anotado, si sigue Report-only y coincide con alcance.

```powershell
& ".\lab-04\demo-02-acceso-condicional\scripts\Invoke-ReportOnlyPolicy.ps1" -Tenant $tenant -TestAlias $alias -Mode Reset -Apply
```

**Alternativa gráfica:** Entra ID → Conditional Access → Policies → identifica ID del ejercicio → Delete con confirmación, nunca otras políticas.

**Resultado esperado:** Objeto de práctica ausente; políticas vigentes intactas.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/conditional-access/concept-conditional-access-report-only)

## Evaluación

**Pregunta:** ¿Puede una política en Report-only bloquear el inicio de sesión?

**Respuesta:** No aplica el control de esa política. Otras directivas en On sí pueden aplicar sus requisitos; los logs permiten separar los resultados.

[Laboratorio oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)
