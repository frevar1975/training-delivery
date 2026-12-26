# Lab 04 – Controlar inicio de sesión y proteger comunicaciones

**100 minutos · 4 demos · Adaptación del curso oficial AB-650 a un tenant autorizado E5.**

Caso: el área de Finanzas necesita recuperación de acceso y protección de correo sin debilitar controles existentes. La estrategia es inspeccionar, acotar, observar y restaurar.

| Demo | Tema | Minutos | Modalidad |
|---|---|---:|---|
| 04.01 | [Métodos de autenticación, passkeys y SSPR](demo-01-metodos-sspr/README.md) | 25 | Híbrido |
| 04.02 | [Conditional Access en Report-only y evidencia](demo-02-acceso-condicional/README.md) | 30 | Real · Report-only |
| 04.03 | [Defender for Office 365: alcance de protección](demo-03-defender-politicas/README.md) | 25 | Híbrido |
| 04.04 | [Investigación de incidentes y campaña de capacitación](demo-04-investigacion/README.md) | 20 | Simulación + portal |

## Preparación y límites
- Mantén el administrador y cuentas de emergencia fuera del alcance; utiliza usuarios de laboratorio no administradores.
- El índice central propaga el dominio a las demos. Valida dependencias: `.\Test-DemoRequisitos.ps1 -Demo 04.01` (cambia el código según la demo).
- En 04.01 y 04.03 las lecturas son PowerShell; las escrituras autorizadas son por portal y se registran/restauran manualmente. No alteres ámbitos globales ni protecciones vigentes.
- En 04.02 la política creada por script es exclusivamente Report-only, para un solo usuario. Conserva el archivo de estado local hasta retirar exactamente ese ID. Si la API falla, no repitas una escritura sin revisar.
- En 04.04 el caso es completamente sintético, sin envío de mensajes. Si se crea campaña, queda Draft.
- El E5 de prácticas puede no incluir todos los servicios del tenant E7 oficial. Consulta licencia, roles, estado de ingesta y disponibilidad; usa la alternativa indicada en la demo.
- Los scripts requieren prueba en tenant real. El modo report-only no sustituye otras políticas ni garantiza que un inicio real tenga éxito.

## Evidencia para el alumno

Conserva localmente una tabla con: cuenta de prueba anonimizada, configuración base, alcance, modo de política, resultado observado (o simulado), objeto propio creado y restauración. No publiques evidencia real en GitHub.

## Material
[Guía para el instructor y ejercicio individual](delivery/LAB-04.md) · [Lab oficial de Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)

## Solución de errores frecuentes

| Síntoma | Acción segura |
|---|---|
| WAM o MFA al conectar | Abre una consola limpia del servicio y autentícate interactivamente como el administrador autorizado; valida el contexto. No desactives MFA. |
| Graph 403 | Comprueba el rol y el consentimiento de los scopes requeridos. No eleves permisos indiscriminadamente ni retires controles. |
| Graph 429 / propagación | Espera y consulta nuevamente; si ocurrió en una escritura, revisa objetos por ID/nombre antes de reintentar. |
| Informe de métodos o sign-in sin datos | Verifica licencias, registro e ingesta; marca el resultado como pendiente, no como fallo probado. |
| Estado local perdido de 04.02 | Detente. Revisa ID y alcance manualmente en portal; nunca borres por nombre solamente. |
| Defender sin cmdlets/Training | Verifica licencia MDO y RBAC; usa el modo lectura y/o caso sintético. |
