# Demo 04.03 – Defender for Office 365: alcance de protección

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

Duración: **25 minutos**. Modalidad: **Híbrido**. Preparada; no validada integralmente contra el tenant real.

## Problema y objetivo
Finanzas recibe mensajes sospechosos. Antes de crear una regla hay que saber qué protección ya aplica y evitar debilitarla.

## Requisitos
ExchangeOnlineManagement 3.11.1, Windows PowerShell 5.1, rol de lectura de seguridad/Exchange y licencia MDO apropiada. Para crear políticas, rol autorizado y solo grupo mail-enabled de cuentas de laboratorio. No usar cuentas reales, dominios completos ni crear excepciones permisivas.

## Inicio
Desde la raíz del curso, en Windows PowerShell 5.1 x64, ejecuta:

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.03
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
$tenant = Read-Host 'Dominio autorizado .onmicrosoft.com'
$alias = Read-Host 'Alias de cuenta autorizada (antes de @)'
```

Abre el índice único y usa los comandos desde la raíz del curso. Nunca publiques contraseñas, identificadores de actividad real ni archivos de estado.

## 1. Inventariar políticas y reglas (READ)

Ejecuta desde una consola limpia de Exchange. El script lista políticas, reglas, prioridades, filtros y protecciones preset/built-in; no modifica nada. Si faltan cmdlets, revisa RBAC y licencias en el portal.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.03
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
& ".\lab-04\demo-03-defender-politicas\scripts\Get-MailProtectionScope.ps1" -Tenant $tenant -AdminAlias $alias
```

**Alternativa gráfica:** Defender → Email & collaboration → Policies & rules → Threat policies. Revisa preset security policies, Anti-spam, Anti-phishing, Safe Links y Safe Attachments.

**Resultado esperado:** Mapa de reglas y excepciones; no se infiere protección efectiva solo por existir una política.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/preset-security-policies)

## 2. Crear grupo específico de prueba (PORTAL)

Solo si hay autorización y no existe un grupo del escenario: crea un mail-enabled security group AB650-L4-Finance (alias ab650-l4-finance) con dos buzones de laboratorio licenciados. Valida su SMTP y miembros. Si el dominio predeterminado difiere del onmicrosoft.com, usa el SMTP real en portal y no confundas ausencia del alias con ausencia del grupo. Si no hay autorización usa solo inventario.

**Alternativa gráfica:** Exchange admin center → Recipients → Groups → Add group → Mail-enabled security. Registra ID, SMTP y miembros; excluye administradores y usuarios reales.

**Resultado esperado:** Grupo único, exclusivamente de prueba. No usar un grupo de distribución amplio.

[Portal](https://admin.exchange.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/anti-spam-policies-configure)

## 3. Configurar protección acotada (PORTAL)

En un tenant dedicado y si no hay preset superior, crea AB650-L4-AntiSpam y AB650-L4-AntiPhish únicamente para el grupo de prueba. Mantén como mínimo la protección vigente; configura acciones de cuarentena/revisión según recomendación y no introduzcas allow lists, exclusiones o bypass. Si ya existe protección Strict/Standard que tiene precedencia, explica el caso sin añadir una regla redundante. No envíes mensajes peligrosos de prueba.

**Alternativa gráfica:** Defender → Threat policies → Anti-spam → Create inbound policy; Anti-phishing → Create. En destinatarios, Groups: el grupo exacto. Valida filtros, prioridad y confirmación antes de guardar; registra IDs/nombres.

**Resultado esperado:** Regla acotada y no debilitada; o simulación/lectura justificada. Una política personalizada puede no ser efectiva por precedencia.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/anti-phishing-policies-configure)

## 4. Verificar Safe Links y Safe Attachments (READ)

Contrasta destinatario de prueba, reglas, excepciones y la precedencia de presets/built-in. Si no hay cobertura comprobable, documenta brecha; no afirmes protección solo por existencia de objetos. No desactives políticas de otros usuarios.

```powershell
& ".\lab-04\demo-03-defender-politicas\scripts\Get-MailProtectionScope.ps1" -Tenant $tenant -AdminAlias $alias
```

**Alternativa gráfica:** Defender → Threat policies → Safe Links / Safe Attachments; revisa reglas, presets y exclusiones. Consulta policy details.

**Resultado esperado:** Evidencia de cobertura o brecha del test; no prueba de detección real.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/safe-links-policies-configure)

## 5. Cerrar y restaurar (PORTAL)

Si creaste objetos con autorización, elimina únicamente las dos políticas propias del ejercicio (reglas asociadas) tras cotejar los nombres/IDs anotados y su único grupo; retira el grupo solo si lo creaste y está libre de dependencias. Antes de tocar objetos existentes, detente. Repite inventario.

**Alternativa gráfica:** Defender → Threat policies → políticas propias → Delete/confirm; Exchange → Groups → grupo del ejercicio solo si es propio y no tiene dependencias.

**Resultado esperado:** Línea base conservada. Sin cambios si se siguió el modo lectura.

[Portal](https://security.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/defender-office-365/safe-attachments-policies-configure)

## Evaluación

**Pregunta:** ¿Por qué ver una política Safe Links en el portal no demuestra que cubra a un destinatario?

**Respuesta:** La cobertura depende de una regla aplicada, destino, excepciones, precedencia y licencias. Primero revísalos.

[Laboratorio oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)
