# SC-900 · Día 4 · Demo 02 — Microsoft Purview y Compliance Manager

**EducaciónIT Argentina · Lab 12 de XtremeLabs · 12 minutos estimados**

[Volver a la Demo 01B — Microsoft Priva](../demo-01b-microsoft-priva/README.md)

## El caso de la clínica

Después de revisar el acceso a la planilla de pacientes, la dirección de la clínica quiere saber qué controles de protección de datos tiene implementados, cuáles dependen de Microsoft y qué conviene mejorar primero.

Al terminar, vas a poder explicar la puntuación que muestra el portal y recomendar una acción concreta. Usá los datos de tu entorno de laboratorio. La clínica es ficticia.

> **Práctica de solo lectura.** No hace falta activar pruebas, crear evaluaciones, cambiar el estado de las acciones ni modificar políticas. Anotá tus observaciones fuera del repositorio y evitá incluir credenciales o datos personales.

## Tarea 1 · Explorá Microsoft Purview (3 minutos)

1. Abrí Edge en la máquina virtual e ingresá al [Centro de administración de Microsoft 365](https://admin.microsoft.com).
2. Iniciá sesión con la cuenta de administrador asignada en **Info** de XtremeLabs. Si aparece el registro de autenticación multifactor, seguí las indicaciones del laboratorio.
3. En el menú izquierdo, seleccioná **Show all → Admin centers → Microsoft Purview**. También podés abrir [Microsoft Purview](https://purview.microsoft.com) directamente.
4. Si aparece la bienvenida, seleccioná **Get started**. En **Home**, recorré las tarjetas de cumplimiento, soluciones y recomendaciones. Buscá **Know your data** si está disponible.
5. Seleccioná **View all solutions**. Localizá **Compliance Manager** dentro de **Risk and Compliance** y dejá la pestaña abierta.

**Comprobación** — ¿Qué tarjeta te ayuda a evaluar el estado general de la organización y cuál te permite explorar las soluciones disponibles?

## Tarea 2 · Investigá el cumplimiento de la clínica (9 minutos)

### 1. Interpretá la puntuación (2 minutos)

Abrí **Solutions → Compliance Manager → Overview**. Si ya estás en la lista de soluciones, seleccioná la tarjeta **Compliance Manager**. Desplazate hacia abajo y buscá estos indicadores.

| Indicador | Qué representa |
|---|---|
| **Compliance score** | Proporción de puntos obtenidos respecto de los puntos posibles en las evaluaciones incluidas. |
| **Your points achieved** | Puntos obtenidos por acciones a cargo de tu organización. |
| **Microsoft managed points achieved** | Puntos correspondientes a acciones administradas por Microsoft. |

Por ejemplo, si el panel mostrara 70 de 100 puntos posibles, la puntuación sería del 70 %. Ese porcentaje mide progreso en las acciones evaluadas. **No acredita que la clínica cumpla el 70 % de una ley ni equivale a una certificación.**

### 2. Elegí una mejora (2 minutos)

1. Abrí **Improvement actions** y revisá los filtros. Si hay acciones pendientes, seleccioná una que ayude a proteger información de pacientes. Si no, abrí cualquier acción disponible.
2. Leé su descripción, el estado, los puntos posibles y las instrucciones de implementación. ¿Qué riesgo reduciría en la clínica?
3. Volvé mediante **Improvement actions** en la ruta de navegación superior.
4. Dentro de **Compliance Manager**, abrí **Solutions**. Compará los puntos obtenidos y los que quedan disponibles por solución. Este menú muestra el aporte de cada solución a la puntuación.

Después de implementar una mejora, el panel puede tardar hasta 24 horas en reflejar el cambio. En este recorrido solo vas a identificarla.

### 3. Separá responsabilidades (3 minutos)

1. Abrí **Assessments** y buscá **Data Protection Baseline for Microsoft 365**, la evaluación inicial de protección de datos.
2. En **Progress**, revisá el avance. En **Controls**, elegí un control y leé su objetivo.
3. Compará **Your improvement actions** y **Microsoft actions**. Registrá un ejemplo de cada parte.
4. Abrí **Regulations** y elegí una norma disponible. Revisá sus controles y las acciones de cada parte. ¿Qué tendría que comprobar la clínica por su cuenta?

Una norma describe requisitos. Una evaluación permite seguir el avance de la organización frente a esos requisitos. Que una norma aparezca en el catálogo no determina si se aplica a la clínica.

### 4. Revisá las notificaciones (2 minutos)

1. En **Policies**, buscá **Compliance Manager Default Alert Policy**. Si está disponible, abrila y revisá los eventos que contempla.
2. Desplegá **Actions** para ver las opciones. Salí sin modificar la política.
3. Abrí **Alerts**. En un entorno nuevo, la lista puede estar vacía. Eso solo indica que no hay alertas visibles en esa vista.
4. Volvé a **Home** y cerrá la pestaña de Purview.

Si una sección no aparece o todavía no tiene datos, anotá qué información faltó y seguí con la siguiente. Evitá inventar valores para completar el ejercicio.

## Tu recomendación a la dirección

Completá estas frases con lo que observaste.

- La puntuación visible es ___ y mide ___.
- Microsoft se ocupa de ___ y la clínica debe verificar ___.
- Recomiendo priorizar ___ porque reduce el riesgo de ___.
- Para comprobar el avance volvería a ___.

## Autoevaluación

<details>
<summary>¿Por qué un entorno nuevo puede tener puntos desde el primer día?</summary>

Compliance Manager parte de una evaluación inicial y reconoce acciones administradas por Microsoft y controles que ya puede detectar en el entorno.

</details>

<details>
<summary>¿Una puntuación del 100 % demuestra que la clínica cumple todas sus obligaciones legales?</summary>

No. Refleja los puntos de las evaluaciones incluidas. La clínica debe determinar qué requisitos le corresponden y validar la eficacia de sus controles.

</details>

<details>
<summary>¿Dónde buscarías un informe de auditoría de Microsoft y dónde revisarías las mejoras pendientes de la clínica?</summary>

En <strong>Service Trust Portal</strong> buscarías el informe de Microsoft. En <strong>Compliance Manager → Improvement actions</strong> revisarías las mejoras de la clínica.

</details>

## Documentación de Microsoft

- [Introducción a Compliance Manager](https://learn.microsoft.com/es-es/purview/compliance-manager)
- [Cómo se calcula la puntuación de cumplimiento](https://learn.microsoft.com/es-es/purview/compliance-manager-scoring)

[Continuar con la Demo 03 — Etiquetas de confidencialidad](../demo-03-sensitivity-labels/README.md)
