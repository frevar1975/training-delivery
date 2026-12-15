# SC-900 · Día 4 · Demo 01B — Recorrido por Microsoft Priva

**EducaciónIT Argentina · Práctica complementaria · 4 minutos**

[Volver a la Demo 01 — Service Trust Portal y Trust Center](../demo-01-service-trust-portal/README.md)

## El caso de la clínica

Una clínica guarda una planilla con nombres, teléfonos y fechas de consulta en SharePoint. Solo el equipo de admisión necesita verla, pero la carpeta se compartió con todo el personal.

**Tu objetivo es identificar dónde investigarías esa exposición y qué tipo de política ayudaría a detectarla.** El caso es ficticio. Podés resolverlo aunque el portal esté vacío.

## 1. Entrá desde Microsoft Purview · 1 minuto

1. Abrí Edge en la máquina virtual de XtremeLabs. Usá la cuenta de Microsoft 365 de la pestaña **Info**.
2. Ingresá a [Microsoft Purview](https://purview.microsoft.com).
3. En el menú izquierdo, elegí **Solutions → Related portals → Microsoft Priva**.
4. Comprobá que el encabezado diga **Microsoft Priva**. Si estás en **Home**, abrí **Privacy Risk Management** desde las soluciones disponibles.

Si no encontrás el acceso en Purview, usá el [enlace directo a Microsoft Priva](https://purview.microsoft.com/priva).

> Si aparece **Setting up apps**, esperá a que termine la carga. Si ves **Buy privacy risk management** o alguna sección está restringida, seguí con las opciones visibles y la tabla de abajo. No necesitás comprar una suscripción, activar una prueba, cargar datos ni crear políticas.

## 2. Explorá Privacy Risk Management · 2 minutos

Recorré el menú izquierdo. En cada sección, relacioná lo que ves con la planilla de la clínica.

| Sección | Qué explorar | Pregunta para el caso |
|---|---|---|
| **Overview** | Leé el resumen o la pantalla de bienvenida. | ¿Qué riesgo supone que toda la clínica pueda abrir la planilla? |
| **Policies** | Revisá las directivas visibles. Si aparece **Data overexposure**, leé su descripción. | ¿Qué regla ayudaría a identificar un archivo con acceso demasiado amplio? |
| **Alerts** | Observá si hay avisos. Dejá las alertas en su estado actual. | ¿Dónde investigarías una posible exposición detectada por una política? |
| **Classifiers** | Desplegá el menú y revisá los tipos de información disponibles. | ¿Qué dato de contacto de la planilla intentarías reconocer? |
| **Reports** | Revisá los títulos de los informes disponibles. | ¿Qué información te serviría para evaluar si el riesgo disminuyó con el tiempo? |

Una lista vacía de alertas solo indica que no ves alertas en esa vista. Para saber quién puede abrir la planilla, tendrías que revisar también los permisos de la carpeta en SharePoint.

## 3. Resolvé el caso · 1 minuto

Antes de abrir las respuestas, intentá explicar qué dato querés reconocer, qué situación representa el riesgo y dónde la investigarías.

<details>
<summary>¿Qué diferencia hay entre reconocer un teléfono y detectar una exposición?</summary>

Un clasificador ayuda a reconocer un dato, por ejemplo un número telefónico. El riesgo aparece porque personas que no necesitan ese dato pueden acceder al archivo. Una política de <strong>Data overexposure</strong> ayuda a detectar ese acceso demasiado amplio.

</details>

<details>
<summary>¿Dónde buscarías la regla y dónde investigarías un aviso?</summary>

En <strong>Policies</strong> revisarías la regla. En <strong>Alerts</strong> buscarías los avisos que haya generado. El caso es ficticio, por lo que no esperes encontrar una alerta de la clínica en XtremeLabs.

</details>

<details>
<summary>¿Qué portal elegirías si la clínica pidiera un informe de auditoría de Microsoft?</summary>

Usarías <strong>Service Trust Portal</strong> para buscar el informe. En <strong>Trust Center</strong> consultarías los compromisos públicos de Microsoft. En <strong>Priva</strong> investigarías riesgos sobre los datos personales que maneja la clínica.

</details>

Para continuar con la clasificación de datos, volvé a la pestaña de [Microsoft Purview](https://purview.microsoft.com).

## Documentación de Microsoft

- [Acceso a los portales relacionados desde Purview](https://learn.microsoft.com/en-us/purview/purview-portal#related-portals)
- [Portal de Microsoft Priva](https://learn.microsoft.com/en-us/privacy/priva/priva-portal)
- [Políticas de administración de riesgos de privacidad](https://learn.microsoft.com/en-us/privacy/priva/risk-management-policies)
