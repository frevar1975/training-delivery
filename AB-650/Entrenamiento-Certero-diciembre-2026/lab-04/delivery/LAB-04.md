# Laboratorio 04 – Controlar el inicio de sesión y proteger comunicaciones

## Instructor: 100 minutos

| Tiempo | Actividad | Evidencia |
|---|---|---|
| 00:00–00:25 | 04.01 – métodos, passkeys, SSPR y protección de contraseña | Distinguir habilitación, registro, capacidad |
| 00:25–00:55 | 04.02 – Conditional Access Report-only | Scope de un usuario, What If, logs o ausencia explícita |
| 00:55–01:20 | 04.03 – Defender y protección de correo | Destinatario, regla, prioridad y excepciones |
| 01:20–01:40 | 04.04 – investigación y capacitación | Evidencia sintética y borrador, nunca envío |

Antes de clase: reservar cuenta de prueba no administrativa habilitada; confirmar licencia Entra/MDO, roles, autenticar en consola limpia y verificar módulos. Preparar métodos de laboratorio sin datos personales. Eliminar solo artefactos propios tras evaluación. No compartir contraseña, estado JSON ni evidencia real.

## Ejercicio individual (40–50 minutos)

**Caso:** Finanzas quiere mejorar la recuperación de cuentas y MFA y revisar su cobertura de correo. El alumno dispone de un usuario y grupo de prácticas autorizados; si no hay licencia/permiso, realiza una decisión simulada.

1. (10 min) Ejecutar lectura 04.01; interpretar configuración, registro y capacidad. Proponer alcance de SSPR sin alterar el resto del tenant.
2. (15 min) Diseñar y, solo si está autorizado, evaluar política 04.02 en Report-only; comparar What If para usuario dentro/fuera. Identificar qué evidencia falta. Retirar únicamente la política propia.
3. (15 min) Ejecutar lectura 04.03; localizar regla aplicable y comprobar presets, prioridad y exclusiones. Proponer control sin desactivar protección.
4. (10 min) Resolver caso 04.04 y diseñar plan educativo sin iniciar campañas.

**Entrega:** tabla con línea base, control propuesto, alcance, observación (real/simulada/pendiente), riesgo y estado final. No publicar datos reales.

## Rúbrica (10 puntos)

| Criterio | Puntos |
|---|---:|
| Distingue Enabled, Registered y Capable, y respeta alcance SSPR | 2 |
| Report-only acotado; no confunde What If y registro real | 3 |
| Identifica cobertura y precedencia Defender sin debilitar políticas | 3 |
| Separa evidencia, hipótesis y respuesta; cierre sin envío | 2 |

## Cierre y preguntas
- ¿Qué ocurre si un usuario está fuera del grupo SSPR? No cambiar la política de todos como solución; evaluar alcance y eligibilidad.
- ¿Por qué Report-only no reemplaza los controles en On? Solo evalúa su política, los controles existentes continúan.
- ¿Qué diferencia hay entre regla y política Defender? La política contiene configuración y la regla delimita destinatarios, estado y prioridad.
- ¿Qué harías si un tenant recién creado no tiene alertas? Mostrar navegación y usar evidencia sintética claramente etiquetada; no inventar telemetría.

[Lab 4 de Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/04-control-sign-in-protect-communications.html)
