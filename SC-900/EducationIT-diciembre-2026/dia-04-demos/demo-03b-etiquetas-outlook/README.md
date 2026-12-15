# SC-900 · Día 4 · Demo 03B — Aplicá una etiqueta en Outlook y comprobá el resultado

[Volver al Lab 13 — Etiquetas de confidencialidad](../demo-03-sensitivity-labels/README.md)

**Práctica rápida · 5 minutos con una etiqueta ya publicada**

La dirección de una clínica quiere que sus correos de planificación lleven una advertencia visible. Vas a enviar un mensaje con datos ficticios a tu propio buzón y comprobar qué agregó Outlook al aplicar una etiqueta de Microsoft Purview.

## 1. Elegí una etiqueta que puedas probar

1. Abrí [Outlook en la web](https://outlook.office.com/mail/) con tu cuenta del laboratorio y elegí **New mail**.
2. Arriba a la derecha del borrador, desplegá el escudo de **Sensitivity**. Anotá si el correo ya tiene seleccionada una etiqueta.
3. Buscá **TOP SECRET**. Ese fue el nombre usado en la prueba. Si tu entorno tiene otras etiquetas, elegí una publicada para correo con encabezado y pie de página configurados.
4. Si tenés acceso a [Purview](https://purview.microsoft.com), abrí **Solutions → Information Protection → Sensitivity labels**. Seleccioná la etiqueta y revisá **Scope → Email** y **Content marking**. Anotá el texto de **Header** y **Footer** para compararlo después.

Si no tenés ninguna etiqueta con marcas, podés seguir la preparación opcional más abajo en un entorno de práctica autorizado. La publicación puede tardar hasta 24 horas.

## 2. Enviate el mensaje

En **To**, elegí únicamente tu propia dirección del laboratorio. Usá como asunto **SC-900 | Planificación estratégica 2027**. Copiá solo el cuerpo siguiente, sin agregar las marcas a mano.

> Estimado equipo:
>
> Se comunica la planificación estratégica para la gestión 2027.
>
> - Presupuesto anual de USD 5.000.000
> - Inversión tecnológica de USD 850.000
> - Incremento salarial previsto del 15 %
>
> Información exclusiva del directorio.

Elegí **TOP SECRET** o la etiqueta equivalente en **Sensitivity**. Verificá la selección y el destinatario antes de pulsar **Send**. Abrí el mensaje recibido en la bandeja de entrada.

## 3. Compará el mensaje recibido con el original

| Qué revisar | Resultado observado con TOP SECRET |
|---|---|
| Antes del saludo | Apareció **DEMO MS 4002**. |
| Después de la última frase | Apareció **DEMO MS 4002** otra vez. |
| Lista de mensajes | Se vio un candado junto al mensaje. |
| Marca de agua | Outlook no aplica marcas de agua a correos. |
| Reenvío | Se veía **Forward**. No se comprobó si otro destinatario podía reenviar el mensaje. |

**Tu evidencia** es la coincidencia entre los textos configurados en Purview y los que Outlook agregó al mensaje. Si usaste otra etiqueta, buscá sus propios textos. La etiqueta se eligió manualmente. Outlook agregó las marcas al aplicarla.

En otra prueba con **Confidencial – Finanzas** no se observaron marcas adicionales. El nombre de la etiqueta no determina qué aparece en el correo. Para conocer los permisos, revisá **Control access**. Un envío a tu propia cuenta no demuestra qué puede hacer un tercero.

## Preparación opcional · Creá tu propia etiqueta de RRHH

Esta parte requiere permisos de administración. Trabajá en un tenant de práctica autorizado. Si solo tenés acceso como alumno, usá una etiqueta disponible y evitá modificar la configuración compartida.

### A. Crear la etiqueta

1. En **Information Protection → Sensitivity labels**, elegí **Create → New sensitivity label**.
2. En **Name** y **Display name**, escribí **Confidencial RRHH**. Como descripción para usuarios usá «Información salarial y contractual de Recursos Humanos». Si ya existe, revisá su configuración antes de crear otra.
3. En **Scope**, seleccioná **Files & other data assets** y **Emails**. Dejá reuniones y sitios fuera del alcance de la práctica.
4. En **Items**, activá **Apply content marking**. Dejá **Control access** desactivado para esta prueba visual. Las marcas por sí solas no restringen la lectura.
5. Activá **Content marking** y usá **Customize text** en cada opción. Esta es una configuración sugerida para reproducir la práctica.

| Opción | Texto | Formato sugerido |
|---|---|---|
| Add a watermark | CONFIDENCIAL | Rojo, diagonal, 48 pt |
| Add a header | INFORMACIÓN CONFIDENCIAL | Rojo, centrado, 14 pt |
| Add a footer | Uso exclusivo de Recursos Humanos | Gris, centrado, 10 pt |

6. Dejá **Auto-labeling for files and emails** desactivado. Revisá el resumen y seleccioná **Create label**.

### B. Publicarla para tu cuenta

1. Seleccioná **Publish label → Create new label policy**. También podés entrar por **Policies → Label publishing policies → Publish labels**.
2. Confirmá que figure **Confidencial RRHH**. En **Admin units**, conservá **Full directory** si corresponde a tu laboratorio.
3. En **Users and groups → Exchange email → Edit**, elegí solo tu cuenta de prueba. Comprobá el alcance antes de seguir. **All users & groups** distribuye la política a toda la organización.
4. En **Policy settings**, dejá las cuatro casillas desmarcadas. En documentos y correos elegí **None** como etiqueta predeterminada. Para aislar la prueba manual, dejá desactivada la herencia de adjuntos.
5. Revisá las demás pantallas sin establecer valores predeterminados adicionales. Usá **SC900-Publish-RRHH** como nombre sugerido y confirmá la creación.
6. En **Label publishing policies**, seleccioná **Refresh** y revisá **Policy sync status**, **Published labels** y **Published to**. Cuando la etiqueta esté disponible en Outlook, repetí la prueba con un borrador nuevo.

**Resultado de la sesión original** — Se creó la etiqueta de RRHH y se completó el asistente de publicación. En la prueba de Outlook todavía no aparecía **Confidencial RRHH**. La etiqueta anterior **Confidencial - Recursos Humanos** era otra distinta. Las marcas verificadas en el correo correspondían a **TOP SECRET**.

## Si Word Online no muestra Sensitivity

1. Abrí un documento nuevo en OneDrive con la misma cuenta. Revisá **Home → Sensitivity**, el menú **…** y el buscador de Word.
2. En Purview, comprobá que la etiqueta incluya archivos y que la política incluya a tu usuario. Una política sincronizada puede tener otros destinatarios.
3. Si administrás SharePoint, verificá la integración desde **Windows PowerShell 5.1**. La instalación del módulo es local. Si PowerShellGet solicita el proveedor NuGet, revisá el aviso y aceptalo para continuar con la instalación.

```powershell
# Solo si el módulo aún no está instalado
Install-Module Microsoft.Online.SharePoint.PowerShell -Scope CurrentUser

# Escribí la URL real del centro de administración de SharePoint de tu laboratorio
$adminUrl = Read-Host "URL de administración de SharePoint (https://<tenant>-admin.sharepoint.com)"
Connect-SPOService -Url $adminUrl
Get-SPOTenant | Select-Object EnableAIPIntegration
```

- **True** indica que la integración está habilitada. En la sesión original devolvió este valor y el botón seguía sin verse en Word Online. La prueba en Word quedó pendiente.
- **False** indica que la integración está deshabilitada. Consultá al administrador antes de activar **Turn on now** en Purview. Ese cambio afecta a toda la organización.

Si el botón sigue sin aparecer, comprobá la licencia de la cuenta y probá una sesión InPrivate. Podés completar la práctica de Outlook mientras investigás Word.

## Autoevaluación

<details>
<summary>¿Por qué apareció el texto dos veces si no lo escribiste?</summary>

La etiqueta tenía el mismo texto configurado como encabezado y pie de página. La selección de la etiqueta fue manual y la inserción de las marcas fue automática.

</details>

<details>
<summary>¿Una marca visible demuestra que está prohibido reenviar el mensaje?</summary>

No. Las marcas identifican el contenido. Los permisos de uso dependen del control de acceso configurado y de los derechos del destinatario.

</details>

[Marcas de contenido en Office](https://learn.microsoft.com/es-es/purview/sensitivity-labels-office-apps) · [Integración con SharePoint y OneDrive](https://learn.microsoft.com/es-es/purview/sensitivity-labels-sharepoint-onedrive-files)

[Continuar con la Demo 04 — DLP en Microsoft Teams](../demo-04-dlp-teams/README.md)
