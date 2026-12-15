# SC-900 · Día 4 · Demo 04 — Detectá datos de tarjeta en Microsoft Teams con DLP

[Volver a la Demo 03B — Etiquetas en Outlook](../demo-03b-etiquetas-outlook/README.md)

**EducaciónIT Argentina · 5 minutos con la política sincronizada**

El área de cobranzas de una clínica necesita confirmar un pago. ¿Qué ocurre cuando alguien incluye un número de tarjeta en el chat? Vas a comparar dos mensajes y comprobar cómo Microsoft Purview Data Loss Prevention (DLP) advierte al remitente.

**Resultado validado en la práctica:** Teams mostró una advertencia con el mensaje de prueba. El bloqueo del envío y la alerta administrativa se comprueban por separado.

## 1. Prepará el chat

Abrí [Microsoft Teams](https://teams.microsoft.com) con tu cuenta de laboratorio. Iniciá un chat individual con otra cuenta de prueba de la misma organización. Usá únicamente los datos ficticios de esta guía.

Si tu entorno ya tiene una regla que identifica **Credit Card Number** en chats internos y muestra **Policy tips**, comenzá directamente con la prueba. Si necesitás configurar el laboratorio, consultá la sección de preparación al final.

## 2. Enviá el mensaje de control

Copiá este texto en el chat y envialo.

```text
Hola, te comparto la información del cliente para
procesar el pago de la factura de diciembre.

Cliente: Juan Pérez
Importe: USD 1.500
```

Observá el mensaje enviado. La regla de números de tarjeta debería dejarlo pasar sin advertencia. Si aparece un aviso, abrilo y revisá qué tipo de dato detectó.

## 3. Enviá el mensaje con la tarjeta ficticia

En el mismo chat, enviá el bloque completo como un solo mensaje. Conservá el texto que acompaña al número para que el clasificador disponga del contexto de pago.

```text
Hola, te comparto los datos de pago del cliente.

Credit Card Number: 4111 1111 1111 1111
Cardholder Name: Juan Perez
Expiration Date: 12/2030

Importe: USD 1.500
```

Buscá el indicador junto al mensaje enviado. En inglés puede aparecer **This message has been flagged. What can I do?** Abrí el aviso y revisá el detalle disponible. El texto exacto depende del idioma y de la regla.

## 4. Compará los resultados

| Pregunta | Qué comprobar |
|---|---|
| ¿Qué cambió entre los mensajes? | El segundo contiene un número de tarjeta de prueba con contexto de pago. El importe es el mismo. |
| ¿Cómo sé si DLP advirtió al remitente? | Aparece un indicador en Teams asociado al mensaje. |
| ¿Cómo sé si se bloqueó? | Revisá si Teams indica un bloqueo y comprobá qué recibió la segunda cuenta. Una advertencia sola no demuestra bloqueo. |
| ¿Tuve que aplicar una etiqueta? | En esta práctica, la regla analiza el tipo de información del mensaje sin que selecciones una etiqueta. |

**Comprobación opcional en Purview.** Si tenés los permisos necesarios, abrí [Microsoft Purview](https://purview.microsoft.com) → **Data Loss Prevention → Alerts**. Buscá por la hora de la prueba y la política. Si hay una alerta, compará la regla, el usuario y la ubicación con tu prueba. Su aparición depende de la configuración y del procesamiento de alertas. El aviso de Teams se puede comprobar sin acceder a este panel.

## Preparación del laboratorio con permisos de administración

En la práctica se aprovechó **Default policy for Teams**, que ya estaba activa para todas las cuentas. Antes de editar una política, revisá su alcance. En un entorno compartido, usá una política de prueba limitada a las cuentas del ejercicio y conservá la configuración general.

1. En **Purview → Data Loss Prevention → Policies**, abrí **Default policy for Teams** o la política de prueba equivalente. Revisá **Locations**, **Rules** y **Mode**.
2. Si necesitás habilitar avisos en el laboratorio autorizado, seleccioná el lápiz **Edit policy**. Conservá el nombre y el alcance administrativo previsto.
3. En **Locations**, verificá **Teams chat and channel messages** y que el remitente esté incluido. No agregues otras ubicaciones para esta prueba.
4. En **Advanced DLP rules**, abrí **Default Teams DLP policy rule** o la regla equivalente. Revisá que detecte **Credit Card Number** con una sola coincidencia y que incluya conversaciones internas.
5. En **User notifications**, seleccioná **On**. Revisá **Policy tips** y habilitá el aviso si aparece como opción independiente. Si está disponible **Customize the policy tip text**, podés usar el siguiente ejemplo.

   > Se detectó un posible número de tarjeta. Usá el canal de pagos autorizado por la organización.

6. Revisá **Actions**. Para demostrar una advertencia sin bloqueo, usá una regla de prueba sin acciones de bloqueo. Conservá las restricciones de las políticas existentes.
7. Seleccioná **Save** en la regla. Completá **Policy mode** y **Finish** para guardar la política. En la prueba original el modo era **On**. Si usás simulación, habilitá **Show policy tips while in simulation mode** cuando esté disponible.
8. Volvé a **Policies**, presioná **Refresh** y comprobá **Sync completed** antes de repetir la prueba con un mensaje nuevo.

## Si no aparece el aviso

- Verificá que estés en el tenant correcto y que el chat incluya otra cuenta del laboratorio.
- Confirmá que el mensaje se envió como texto en el chat. Los archivos adjuntos requieren revisar la ubicación donde se almacenan.
- Revisá el umbral de coincidencias y si la regla exige destinatarios externos. Una regla exclusiva para envíos externos no se activa en este chat interno.
- Comprobá que estén habilitados los avisos al usuario. Teams muestra el indicador en el mensaje. La notificación administrativa es independiente.

## Autoevaluación

<details>
<summary>¿Qué diferencia hay entre esta práctica y la Demo 03B?</summary>

En Outlook elegiste manualmente una etiqueta que agregó marcas visibles. En Teams, DLP evaluó el contenido y la regla determinó qué aviso mostrar.

</details>

<details>
<summary>¿Puede el administrador recibir una alerta sin que el usuario vea una advertencia?</summary>

Sí. Las alertas administrativas y los avisos al usuario se configuran por separado. La política predeterminada de Teams puede detectar tarjetas sin mostrar sugerencias al remitente.

</details>

[Microsoft Learn · DLP en Teams](https://learn.microsoft.com/es-es/purview/dlp-microsoft-teams) · [Política predeterminada para Teams](https://learn.microsoft.com/es-es/purview/dlp-teams-default-policy)
