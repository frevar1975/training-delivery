# SC-900 · Día 4 · Demo 01 — Service Trust Portal y Microsoft Trust Center

**EducaciónIT Argentina · Lab 11 de XtremeLabs · 10 a 15 minutos**

Un banco argentino evalúa migrar a Microsoft 365. El equipo legal quiere conocer los compromisos de privacidad de Microsoft. El auditor necesita un informe independiente y quiere enterarse cuando se actualice.

Tu objetivo es encontrar un recurso para cada equipo y explicar por qué elegiste ese portal.

## ¿Qué diferencia hay entre los dos portales?

| | [Service Trust Portal](https://aka.ms/STP) | [Microsoft Trust Center](https://www.microsoft.com/trust-center) |
|---|---|---|
| Pregunta que responde | ¿Qué evidencias respaldan los controles de Microsoft? | ¿Qué compromisos asume Microsoft? |
| Qué podés consultar | Informes de auditoría, certificados y documentos por región o industria | Principios de privacidad, seguridad, cumplimiento e IA responsable |
| Acceso | Algunos documentos requieren iniciar sesión y aceptar un acuerdo de confidencialidad | La información general es pública |
| En este ejercicio | Guardás un documento y configurás avisos de actualización | Buscás una explicación pública para el equipo legal |

Pensá en una constructora. En su página institucional explica cómo cuida la seguridad en las obras. En un informe de inspección podés comprobar qué se revisó, en qué obra y en qué fecha. **Trust Center** cumple la primera función y **Service Trust Portal** la segunda.

## Antes de empezar

Toda la práctica se realiza en el navegador. Si clonaste el repositorio, podés seguir este README sin instalar ni ejecutar programas.

En XtremeLabs, abrí Microsoft Edge en la máquina virtual. Encontrarás los datos de tu cuenta de Microsoft 365 en la pestaña **Info**. Mantené las credenciales y los documentos restringidos fuera del repositorio.

Si practicás sin una cuenta habilitada, podés explorar las secciones públicas y completar la comparación. Dejá pendientes los pasos que requieran permisos.

## 1. Buscá una evidencia para el auditor

1. Abrí [Service Trust Portal](https://aka.ms/STP) y seleccioná **Sign in**.
2. Ingresá con tu cuenta del laboratorio. Si aparece el acuerdo de confidencialidad, leelo y aceptalo solo si tenés autorización.
3. En **Certifications, Regulations, and Standards**, seleccioná **ISO/IEC**.
4. En **Applicable documents**, buscá un documento sobre ISO 27001 o elegí otro disponible.
5. Revisá el título, la fecha y los servicios cubiertos. Abrí **More Options (…)**.

**Comprobación** — ¿El documento incluye el servicio que quiere contratar el banco? Una certificación de Microsoft no certifica automáticamente al banco. Cada organización debe evaluar los controles que le corresponden.

## 2. Guardá el documento y configurá avisos

1. Seleccioná **Save to Library**.
2. Si aparece la opción de suscribirte, elegí **Yes**.
3. Revisá las opciones de notificación y seleccioná **Save**.
4. Abrí **My Library** y comprobá que figure el título que elegiste.
5. Abrí **(…)** junto al documento y revisá las acciones disponibles.

Guardar el documento te permite encontrarlo después. La suscripción te permite recibir avisos cuando se actualiza.

## 3. Explorá los recursos del sector financiero

1. Volvé al inicio mediante **Service Trust Portal**.
2. Seleccioná **Industry and Regional Resources** → **Financial Services**.
3. Buscá Argentina. Si no aparece, elegí otro país para practicar la navegación.
4. Revisá **Applicable documents** e identificá la jurisdicción cubierta. Un documento de otro país no acredita cumplimiento en Argentina.
5. Volvé al inicio y seleccioná **Resources for your Organization**. El contenido depende de la suscripción y de los permisos de tu cuenta. Si la lista está vacía, continuá con el siguiente paso.

## 4. Buscá una respuesta para el equipo legal

Abrí [Microsoft Trust Center](https://www.microsoft.com/trust-center) en otra pestaña. Dejá abierto el primer portal para poder compararlos.

1. Entrá en **Privacy**. Elegí un compromiso sobre el tratamiento de datos y resumilo en una frase con tus propias palabras.
2. Explorá **Security** y **Compliance**. Identificá qué información ofrece cada sección.
3. Revisá **Responsible AI** y **Products and services**. Buscá un principio de IA responsable y explorá la información de un producto que conozcas.
4. Compará la página de privacidad con el documento del primer portal. ¿Cuál compartirías con el equipo legal? ¿Cuál usarías para verificar el alcance de una auditoría?

## 5. Resolvé el caso

Respondé antes de desplegar las soluciones.

<details>
<summary>¿Dónde encontrarías un enlace público para explicar los compromisos de privacidad de Microsoft?</summary>

En <strong>Microsoft Trust Center</strong>, sección <strong>Privacy</strong>. Compartí el enlace público y tu resumen del compromiso elegido.

</details>

<details>
<summary>¿Dónde buscarías un informe de auditoría y cómo seguirías sus actualizaciones?</summary>

En <strong>Service Trust Portal</strong>. Revisá el alcance y la fecha del informe, guardalo en <strong>My Library</strong> y activá la suscripción si está disponible. Respetá las condiciones de acceso del documento.

</details>

<details>
<summary>¿Qué herramienta usaría el banco para evaluar y gestionar su propio cumplimiento?</summary>

<strong>Microsoft Purview Compliance Manager</strong> permite evaluar el progreso de la organización y gestionar acciones de mejora. Los otros dos portales te ayudan a conocer los compromisos y las evidencias de Microsoft.

</details>

Al terminar, cerrá las pestañas del laboratorio.

[Continuar con la Demo 01B — Recorrido por Microsoft Priva](../demo-01b-microsoft-priva/README.md)
