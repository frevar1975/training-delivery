# SC-900 · Día 4 · Demo 03 — Etiquetas de confidencialidad en Microsoft Purview

**EducaciónIT Argentina · Lab 13 de XtremeLabs · 15 minutos estimados**

[Volver a la Demo 02 — Compliance Manager](../demo-02-purview-compliance-manager/README.md)

## El caso de la clínica

La clínica procesa pagos con tarjeta y recibe correos con información médica. El equipo de admisión necesita clasificar documentos y la clínica quiere evaluar cómo clasificar automáticamente los mensajes que pasan por Exchange Online.

Al terminar vas a poder responder tres preguntas.

| Pregunta | Dónde investigar |
|---|---|
| ¿Qué protección recibe un documento? | **Sensitivity labels** |
| ¿Quién puede elegir la etiqueta en Office? | **Label publishing policies** |
| ¿Cómo detectaría Exchange mensajes que deben etiquetarse? | **Auto-labeling policies** |

Vas a inspeccionar una etiqueta y una política de publicación existentes. Después recorrerás el asistente de una política nueva hasta la pantalla de revisión. **Los tres recorridos terminan con Cancel.** No hace falta ingresar números de tarjeta ni datos de pacientes.

## 1. Abrí Information Protection · 2 min

1. En Edge, abrí el [Centro de administración de Microsoft 365](https://admin.microsoft.com) con la cuenta de administrador de **Info** en XtremeLabs.
2. Seleccioná **Show all → Admin centers → Microsoft Purview**. Si ya tenés abierto [Purview](https://purview.microsoft.com), continuá desde ahí. Si aparece la bienvenida, seleccioná **Get started**.
3. Entrá en **Solutions → Information protection**. Recorré **Overview** y abrí **Sensitivity labels**.

> **Aviso amarillo — Turn on now.** Este botón habilita el procesamiento de archivos de Office con etiquetas cifradas en SharePoint y OneDrive para la organización. Si aparece en el entorno asignado de XtremeLabs, revisá el aviso y seleccioná **Turn on now** como indica el Lab 13. Si no aparece, seguí adelante. El aviso también puede aparecer en **Auto-labeling policies**. Cancelar los asistentes no revierte esta activación. Si practicás en un entorno compartido o de producción, omití la activación salvo que tengas autorización para ese cambio.

## 2. Inspeccioná Highly Confidential · 4 min

Elegí **Highly Confidential** y revisá el resumen. Abrí **Edit label** desde el panel o desde **…**. Avanzá con **Next** sin modificar los valores.

| Pantalla | Qué buscar |
|---|---|
| Detalles básicos | Nombre y descripción que verá el usuario. |
| Scope | A qué tipos de elementos se puede aplicar la etiqueta. |
| Protección de elementos | Qué opciones controlan el acceso y cuáles agregan marcas visibles al contenido. |
| Auto-labeling for files and emails | Buscá la condición **Credit Card Number**. Verificá si la configuración aplica la etiqueta o solo la recomienda. El Lab 13 espera aplicación automática. |
| Groups and sites | Revisá las opciones de protección para grupos y sitios. En el escenario del laboratorio quedan sin configurar. |

En **Review your settings and finish**, seleccioná **Cancel**.

**Comprobación** — Si un usuario ve una marca de confidencialidad en un archivo, ¿dónde comprobarías quién puede abrirlo? Revisá el control de acceso de la etiqueta. Una marca visible por sí sola no restringe la lectura.

## 3. Averiguá quién puede usar la etiqueta · 4 min

1. Expandí **Policies → Label publishing policies**.
2. Seleccioná **Highly Confidential Policy → Edit policy**.
3. Recorré las pantallas con **Next** y conservá todos los valores.

| Pantalla | Qué comprobar |
|---|---|
| Choose sensitivity labels to publish | Confirmá que se incluye **Highly Confidential**. |
| Assign admin units | El laboratorio usa **Full directory**. |
| Publish to users and groups | Verificá si la publicación incluye a todos los usuarios. |
| Policy settings | Identificá si se exige aplicar una etiqueta o justificar una reducción de confidencialidad. |
| Default settings for documents | Anotá si hay una etiqueta predeterminada. |
| Default settings for emails | Buscá la opción para que un correo herede la etiqueta de mayor prioridad de un adjunto. Verificá si está habilitada. |
| Meetings and calendar events | Revisá las opciones de herencia entre reuniones de Teams y sus materiales. |
| Fabric and Power BI | Observá si existe una etiqueta predeterminada para ese contenido. |
| Name your policy | El nombre aparece bloqueado al editar la política existente. |

En **Review and finish**, seleccioná **Cancel**.

**Comprobación** — Si la etiqueta se publica para toda la clínica, todos los destinatarios de la publicación pueden elegirla en las aplicaciones compatibles. Los permisos de cifrado determinan quién puede leer un archivo protegido.

## 4. Explorá el etiquetado automático en Exchange · 4 min

Ahora cambiá de caso. La regla de tarjetas corresponde a la etiqueta que acabás de revisar. Para los correos médicos vas a explorar una política independiente del servicio.

1. En **Information protection**, abrí **Auto-labeling policies**. La lista puede estar vacía. Si aparece el aviso amarillo, seguí la indicación del paso 1.
2. Seleccioná **+ Create auto-label policy → Automatically apply labels only**.
3. Elegí **Medical and health** y una plantilla disponible. Anotá su nombre y avanzá con **Next**.
4. Conservá el nombre propuesto. En **+ Choose a label**, elegí **Highly Confidential** si está disponible u otra etiqueta compatible y seleccioná **Add**.
5. Dejá las unidades administrativas en **Full directory**. En ubicaciones, seleccioná únicamente **Exchange email**.
6. Conservá **Common rules**. Expandí la regla de la plantilla y anotá una condición concreta que tendría que cumplir un mensaje.
7. Mantené los valores predeterminados de correo y avanzá hasta las opciones de prueba.
8. Elegí **Leave policy turned off → Next**. En el resumen, verificá la etiqueta, la ubicación y la condición. Seleccioná **Cancel** para salir sin crear la política.
9. Volvé a **Home**. No se ejecutó una simulación ni se etiquetaron correos durante este recorrido.

Si falta una etiqueta, una plantilla o una política del laboratorio, comprobá que estés en el entorno asignado. Si sigue sin aparecer, registrá la diferencia y continuá con las secciones disponibles sin crear objetos de reemplazo.

## 5. Resolvé el caso · 1 min

Completá con lo observado antes de abrir las respuestas.

> La etiqueta protege el documento mediante ___. Pueden seleccionarla ___. En Exchange, la condición que evaluaría la política es ___.

<details>
<summary>¿Por qué puede existir una regla de tarjetas si la lista de Auto-labeling policies está vacía?</summary>

La condición configurada dentro de la etiqueta se evalúa en aplicaciones de Office compatibles mientras se edita un archivo o se redacta un correo. Una política del servicio evalúa mensajes procesados por Exchange o archivos almacenados en SharePoint y OneDrive. Son configuraciones independientes.

</details>

<details>
<summary>¿Publicar Highly Confidential para todos permite que todos lean los documentos cifrados?</summary>

No. La publicación distribuye la etiqueta a los usuarios. Los derechos configurados en el cifrado determinan quién puede abrir el contenido y qué puede hacer con él.

</details>

<details>
<summary>¿Qué diferencia hay entre Leave policy turned off y Cancel?</summary>

La primera opción indica que la política quedaría desactivada si completaras su creación. Cancelar en la revisión evita crearla. Si activaste el procesamiento de archivos desde el aviso amarillo, ese cambio es independiente.

</details>

## Documentación de Microsoft

- [Etiquetado automático en aplicaciones y servicios](https://learn.microsoft.com/es-es/purview/apply-sensitivity-label-automatically)
- [Etiquetas de confidencialidad para archivos de SharePoint y OneDrive](https://learn.microsoft.com/es-es/purview/sensitivity-labels-sharepoint-onedrive-files)

[Continuar con la Demo 03B — Aplicar una etiqueta en Outlook y comprobar el resultado](../demo-03b-etiquetas-outlook/README.md)
