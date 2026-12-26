# Demo 04.01 – Métodos de autenticación, passkeys y SSPR

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

Duración: **25 minutos**. Modalidad: **Híbrido**. Preparada; no validada integralmente contra el tenant real.

## Problema y objetivo
Un empleado pierde el acceso a su cuenta. El administrador necesita habilitar una recuperación segura sin modificar al resto del tenant.

## Requisitos
Graph Authentication 2.41.2; Entra ID P1/P2 para SSPR según licencia; Authentication Policy Administrator para cambios; Reports Reader o rol autorizado para informes. Usuario interno no administrador, habilitado y con licencia apropiada; dispositivo/método de laboratorio compatible, no teléfono personal. Si el tenant compartido ya tiene una política, no cambies su alcance.

## Inicio
Desde la raíz del curso, en Windows PowerShell 5.1 x64, ejecuta:

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.01
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
$tenant = Read-Host 'Dominio autorizado .onmicrosoft.com'
$alias = Read-Host 'Alias de cuenta autorizada (antes de @)'
```

Abre el índice único y usa los comandos desde la raíz del curso. Nunca publiques contraseñas, identificadores de actividad real ni archivos de estado.

## 1. Validar e inspeccionar (READ)

Abre una consola limpia, valida dependencias y consulta política y registro para la cuenta de prueba. El informe puede tardar o carecer de fila.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 04.01
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; corrige requisitos." }
& ".\lab-04\demo-01-metodos-sspr\scripts\Get-AuthenticationReadiness.ps1" -Tenant $tenant -TestAlias $alias
```

**Alternativa gráfica:** Entra ID → Authentication methods → Policies / Activity → Registration details. Revisa Enabled, Registered y Capable como propiedades distintas.

**Resultado esperado:** Estado actual visible, sin cambios. Un 403 o fila ausente es falta de evidencia, no fallo de registro.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/graph/api/authenticationmethodspolicy-get)

## 2. Acotar passkey FIDO2 (PORTAL)

Comprueba que AB650-L4-Auth-Test contiene únicamente personas de práctica. Registra la configuración previa. Si FIDO2 ya está habilitado para todos, solo inspecciona. Si está habilitado para grupos y se autoriza cambiar alcance, agrega únicamente el grupo de prueba preservando todos los destinos y exclusiones existentes. Si está deshabilitado, habilita solo para el grupo en un tenant dedicado y registra cómo volver al estado anterior. No actives perfiles nuevos de passkey ni cambies configuración global de setup o attestation.

**Alternativa gráfica:** Entra ID → Groups → New group (Security, Assigned) si falta → Authentication methods → Policies → Passkey (FIDO2). Comprueba alcance y dispositivos compatibles.

**Resultado esperado:** El usuario de prueba pertenece al grupo autorizado. No se ha ampliado a todos ni alterado configuración de terceros.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/authentication/how-to-authentication-passkeys-fido2)

## 3. Revisar SSPR y password protection (PORTAL)

En Password reset → Properties, registra si SSPR es None, Selected o All y el grupo actual. SSPR Selected admite un grupo; no sustituyas uno existente. Solo en un tenant dedicado con autorización y línea base None, configura Selected para AB650-L4-Auth-Test. Revisa Password protection (lista prohibida y smart lockout) sin modificarlos, porque son globales. No configures métodos en paneles MFA/SSPR legacy.

**Alternativa gráfica:** Entra ID → Password reset → Properties; Authentication methods → Password protection. Preserva cualquier política actual; si ya existe cobertura úsala, si no hay licencia o autorización simula el proceso.

**Resultado esperado:** SSPR scope y protección de contraseña explicados; sin cambios globales no autorizados.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-enable-sspr)

## 4. Probar registro y recuperación (PORTAL)

En una ventana InPrivate como el usuario de laboratorio, abre Security info y registra únicamente un método permitido con dispositivo o llave de laboratorio. Si tiene un método SSPR compatible y aprobado, realiza la recuperación de su propia cuenta en passwordreset.microsoftonline.com, sin mostrar contraseñas. No uses el passkey como sustituto automáticamente de un método admitido por SSPR. Si faltan métodos, dispositivo o licencia, presenta el recorrido sin intentar reset.

**Alternativa gráfica:** Abre https://mysignins.microsoft.com/security-info y https://passwordreset.microsoftonline.com/ únicamente como la cuenta de prueba. No hagas pruebas como administrador.

**Resultado esperado:** Registro/prueba efectivamente observados o anotados como no ejecutados. No asumir éxito a partir de Enabled.

[Portal](https://mysignins.microsoft.com/security-info) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/authentication/tutorial-enable-sspr)

## 5. Verificar y restaurar (PORTAL + READ)

Repite lectura del informe; compara línea base. Retira únicamente la pertenencia o destino añadido por este ejercicio, restaura SSPR solo si fue cambiado por ti y si la línea base y estado actual coinciden. Desregistra solo la credencial de laboratorio creada, con la cuenta de prueba. No restaures una contraseña anterior.

```powershell
& ".\lab-04\demo-01-metodos-sspr\scripts\Get-AuthenticationReadiness.ps1" -Tenant $tenant -TestAlias $alias
```

**Alternativa gráfica:** Revisa en portal las configuraciones anotadas y restaura de forma manual. Detente ante divergencias.

**Resultado esperado:** Línea base conservada y evidencia de la prueba, o limitación explícitamente documentada.

[Portal](https://entra.microsoft.com/) · [Documentación](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-password-ban-bad)

## Evaluación

**Pregunta:** ¿Por qué una política habilitada no demuestra que el usuario ya puede recuperar la contraseña?

**Respuesta:** La disponibilidad del método, su registro y la capacidad de completar requisitos de SSPR son condiciones diferentes. El informe y la prueba del usuario son evidencias complementarias.

[Laboratorio oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)
