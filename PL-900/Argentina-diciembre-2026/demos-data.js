/* Datos prácticos PL-900; sin módulos de teoría ni cuestionarios. */
const docDemos = [
  {
    "id": "03-01",
    "cl": 3,
    "title": "Entornos y preparación del tenant",
    "slides": "70–72",
    "time": "3 min",
    "kind": "Microdemo",
    "portal": "admin",
    "nodes": [
      [
        "Cuenta autorizada",
        "Microsoft Entra"
      ],
      [
        "Centro de administración",
        "Lista de entornos"
      ],
      [
        "Entorno seleccionado",
        "Tipo y región"
      ],
      [
        "Dataverse",
        "Tablas y soluciones"
      ]
    ],
    "steps": [
      [
        "Abrir el centro de administración",
        "Entra en el portal con la cuenta habilitada de {{TENANT}}. En Administrar → Entornos (o sección Entornos), verifica la organización visible. No crees ni elimines entornos."
      ],
      [
        "Identificar el entorno",
        "Abre {{ENTORNO}}. Señala el tipo, región, URL del entorno (si tiene Dataverse) y si es administrado. Compara con el entorno predeterminado solo si está visible."
      ],
      [
        "Confirmar en Maker",
        "Abre make.powerapps.com y selecciona {{ENTORNO}}. Verifica que las tablas estén disponibles. Explica por qué no se comparten recursos automáticamente entre entornos."
      ]
    ],
    "checks": [
      "La cuenta y el entorno coinciden con el perfil seleccionado.",
      "Se distingue Developer, Sandbox, Production y Default sin confundirlos con tenants."
    ],
    "fallback": "Si no tienes rol administrativo, muestra el selector de entornos del Maker Portal y utiliza la comparación conceptual; no solicites elevación para el laboratorio.",
    "links": [
      [
        "Centro de administración",
        "https://admin.powerplatform.microsoft.com/"
      ],
      [
        "Tipos de entorno",
        "https://learn.microsoft.com/power-platform/admin/environments-overview"
      ]
    ],
    "copy": [
      [
        "Validación opcional (PAC CLI ya instalado)",
        "pac auth list\npac env list"
      ]
    ]
  },
  {
    "id": "03-02",
    "cl": 3,
    "title": "Seguridad de datos y políticas DLP",
    "slides": "73–75",
    "time": "4 min",
    "kind": "Microdemo",
    "portal": "admin",
    "nodes": [
      [
        "Usuario de prueba",
        "Identidad"
      ],
      [
        "Rol de seguridad",
        "Permisos sobre tablas"
      ],
      [
        "Dataverse",
        "Datos ficticios"
      ],
      [
        "Política de datos",
        "Grupos de conectores"
      ]
    ],
    "steps": [
      [
        "Inspeccionar un rol",
        "En {{ENTORNO}}, abre Configuración → Usuarios y permisos → Roles de seguridad (si disponible). Inspecciona un rol existente. Señala lectura, creación y escritura; no lo edites."
      ],
      [
        "Mostrar una política",
        "En el centro de administración abre Políticas de datos. Selecciona una política aplicable, si existe, y muestra grupos Empresarial, No empresarial y Bloqueado. Solo inspección."
      ],
      [
        "Comparar escenarios",
        "Un usuario sin lectura no accede a la fila aunque la política permita los conectores. Un usuario con lectura puede tener un flujo bloqueado por una política de datos. Explica que clasificar conectores en grupos distintos restringe su uso conjunto."
      ]
    ],
    "checks": [
      "Se explica correctamente rol versus DLP.",
      "No se cambió ninguna política ni permiso de la organización."
    ],
    "fallback": "Si no hay roles/políticas visibles, utiliza el diagrama: no alteres una política real, especialmente en un tenant compartido.",
    "links": [
      [
        "Roles de seguridad",
        "https://learn.microsoft.com/power-platform/admin/database-security-configure"
      ],
      [
        "Políticas de datos",
        "https://learn.microsoft.com/power-platform/admin/wp-data-loss-prevention"
      ]
    ]
  },
  {
    "id": "03-03",
    "cl": 3,
    "title": "ALM y soluciones",
    "slides": "80–83",
    "time": "3 min",
    "kind": "Microdemo",
    "portal": "apps",
    "nodes": [
      [
        "Desarrollo",
        "Solución no administrada"
      ],
      [
        "Exportar",
        "Paquete administrado"
      ],
      [
        "Prueba / Producción",
        "Importar y validar"
      ],
      [
        "Control de cambios",
        "Versiones y dependencias"
      ]
    ],
    "steps": [
      [
        "Abrir soluciones",
        "En make.powerapps.com selecciona {{ENTORNO}} y ve a Soluciones. Inspecciona una solución de práctica y sus tablas, apps y flujos."
      ],
      [
        "Explicar las dos modalidades",
        "Muestra la opción de exportación (sin ejecutarla si no hay autorización). No administrada: edición en desarrollo. Administrada: distribución a destino. No se puede asumir que todos los componentes se puedan editar directamente en destino."
      ],
      [
        "Identificar dependencias",
        "Señala conexiones, referencias de conexión y variables de entorno cuando existan. No exportes datos reales, ni importes paquetes en producción."
      ]
    ],
    "checks": [
      "Se distingue entorno de solución y managed de unmanaged.",
      "Se identifica una dependencia antes de mover un componente."
    ],
    "fallback": "Si no hay una solución preparada, abre el área Soluciones y usa la arquitectura como explicación.",
    "links": [
      [
        "Conceptos de soluciones",
        "https://learn.microsoft.com/power-platform/alm/solution-concepts-alm"
      ]
    ]
  },
  {
    "id": "03-04",
    "revision": 2,
    "cl": 3,
    "title": "Power Apps: Canvas y Model-driven con la misma tabla",
    "slides": "84–95 · 87 y 88",
    "time": "10 min en clase · 13–15 min recorrido completo",
    "kind": "Microdemo",
    "portal": "apps",
    "nodes": [
      [
        "Canvas App",
        "Operador · captura"
      ],
      [
        "Dataverse",
        "Una tabla de mercadería"
      ],
      [
        "Model-driven App",
        "Supervisor · gestión"
      ],
      [
        "Power Automate",
        "Siguiente clase de automatización"
      ]
    ],
    "downloads": [
      [
        "Descargar Excel de mercadería (20 productos)",
        "datos/Mercaderia_PL900.xlsx"
      ]
    ],
    "steps": [
      [
        "PREPARACIÓN · Descargar el Excel",
        "Descarga Mercaderia_PL900.xlsx de esta página. Tiene 20 productos ficticios, StockActual, StockMinimo, CostoUnitarioARS y otras columnas. Si ya importaste la tabla en {{ENTORNO}}, no vuelvas a cargarla: pasa directamente al paso 3."
      ],
      [
        "CANVAS · Importar y generar aplicación",
        "En make.powerapps.com verifica el entorno {{ENTORNO}}. Inicio → Comenzar con datos → Cargar archivo → Seleccionar desde el dispositivo. Elige el Excel. Revisa el nombre de tabla; puede generarse como Agricultural Inventory Item. Producto debe ser texto y servir de nombre principal si está disponible; Codigo, Categoria, Proveedor y Ubicacion son texto, StockActual y StockMinimo son enteros; CostoUnitarioARS es decimal o moneda. Si seleccionas propiedad de fila, usa Usuario o equipo para la práctica personal. Pulsa Guardar y abrir aplicación. Espera a que estén importados los 20 registros."
      ],
      [
        "CANVAS · Probar registro existente",
        "Ya en Power Apps Studio, pulsa el triángulo ▶ (vista previa, o F5). Busca Semillas de soja (M002). Pulsa el lápiz de edición, cambia StockActual de 35 a 45 y guarda con la marca de verificación. Si la tabla ya fue modificada antes, usa otro valor de prueba y anótalo. Vuelve al diseñador con Esc."
      ],
      [
        "CANVAS · Cambiar título y color",
        "En la vista de árbol expande ScreenContainer1 y selecciona la etiqueta o encabezado que muestra el nombre de la app. En el selector de propiedades superior, elige Text e introduce el título. Para la propiedad Fill, selecciona el contenedor o encabezado que tiene el fondo azul y aplica la fórmula. Si el color está vinculado a una propiedad de tema, usa una opción personalizada disponible. No apliques Fill a toda la pantalla accidentalmente.",
        [
          [
            "Text (título)",
            "\"Sistema de Inventario\""
          ],
          [
            "Fill (color morado, editor en español)",
            "RGBA(116; 39; 116; 1)"
          ]
        ]
      ],
      [
        "CANVAS · Agregar botón con Power Fx",
        "En el menú izquierdo pulsa + (Insertar) → Botón. Inserta el botón dentro de un contenedor que permita mostrarlo. Selecciona el botón, configura su texto como Verificar inventario y elige OnSelect en el selector de propiedades. Aplica la fórmula. El botón muestra un aviso; no valida ni cambia realmente los datos.",
        [
          [
            "Text o etiqueta del botón",
            "\"Verificar inventario\""
          ],
          [
            "OnSelect (editor en español)",
            "Notify(\"Inventario verificado\"; NotificationType.Success)"
          ]
        ]
      ],
      [
        "CANVAS · Guardar y publicar",
        "Pulsa F5 o ▶ y verifica que el botón muestra una notificación. Regresa al diseñador. Guarda (icono de disquete); si quieres mostrar la app publicada, haz clic en Publicar en el entorno de práctica. No compartas con usuarios fuera del laboratorio. La aplicación puede conservar el nombre Agricultural Inventory Item o renombrarse desde sus detalles."
      ],
      [
        "MODEL-DRIVEN · Crear solución de práctica",
        "Regresa a make.powerapps.com y confirma {{ENTORNO}}. Menú izquierdo → Soluciones. Abre una solución no administrada de práctica o selecciona Nueva solución. Nombre: PL900 Gestión de Mercadería; elige un publicador permitido (si ya tienes uno de laboratorio, reutilízalo). Crea la solución. En ella selecciona Agregar existente → Tabla y elige la tabla importada si aún no forma parte de la solución. No crees una segunda tabla ni elijas una tabla de otro alumno."
      ],
      [
        "MODEL-DRIVEN · Crear aplicación",
        "Dentro de la solución selecciona Nuevo → Aplicación → Aplicación basada en modelo (Model-driven app). Nombre: PL900 Gestión de Mercadería. Pulsa Crear para abrir el diseñador moderno."
      ],
      [
        "MODEL-DRIVEN · Agregar la tabla existente",
        "En el diseñador pulsa Agregar página → Tabla de Dataverse. Busca Agricultural Inventory Item (o el nombre con que importaste Mercaderia). Selecciona esa tabla y Agregar. Observa la vista previa de la lista y el formulario generados. No diseñes pantallas desde cero. Si no aparecen todas las columnas, utiliza una vista o formulario de práctica existente; opcionalmente ajusta su diseño en otra sesión."
      ],
      [
        "MODEL-DRIVEN · Guardar, publicar y ejecutar",
        "Pulsa Guardar y publicar (o Guardar y luego Publicar). Pulsa ▶ Reproducir para abrir la aplicación. Busca el código M002 o el producto Semillas de soja. Abre el registro y confirma el stock 45 (o el valor de prueba anotado). Si no lo ves, actualiza la vista y confirma tabla, entorno y permisos."
      ],
      [
        "INTEGRACIÓN · Evidencia entre ambas apps",
        "Desde Canvas ajusta StockActual de M002 a 48 y guarda. En Model-driven actualiza la vista o vuelve a abrir M002: debe aparecer 48 sin reimportar Excel. Prueba el sentido inverso si hay tiempo: edita a 50 desde Model-driven, guarda y actualiza Canvas; vuelve a abrir el registro. Explica: una tabla, dos interfaces. La importación creó una tabla en Dataverse, no una sincronización en vivo con el Excel original."
      ],
      [
        "CIERRE · Comparar y conectar con Power Automate",
        "Canvas prioriza diseño y controles personalizados, con varios orígenes posibles. Model-driven utiliza Dataverse, con vistas y formularios estructurados. Pregunta: ¿qué usarías para registrar stock desde móvil y qué para el supervisor? Muestra el caso de stock actual ≤ mínimo (p. ej. M010 Film stretch: 0 y 15), que servirá de ejemplo para un flujo. El recorrido completo tarda 13–15 min; durante el bloque de 10 min, prepara la importación antes de la clase y usa los pasos de visualización y comprobación."
      ]
    ],
    "checks": [
      "El Excel se importa una sola vez y la tabla muestra 20 productos ficticios.",
      "Canvas permite editar el registro M002 y muestra una notificación con el botón.",
      "Model-driven utiliza exactamente la misma tabla y muestra el stock modificado al actualizar la vista.",
      "Se explica diferencia entre interfaz de usuario y datos, sin confundir app publicada con solución administrada."
    ],
    "fallback": "Si no hay permiso o licencia para crear una de las apps, utiliza la tabla de prueba desde Maker y muestra ambas experiencias en un entorno autorizado. Si faltan registros, espera a que finalice la importación y valida todas las filas. Si Power Fx usa comas en tu configuración, sustituye los separadores de argumentos por comas. No vuelvas a importar el Excel si la tabla ya existe.",
    "links": [
      [
        "Importar Excel a Dataverse y crear Canvas",
        "https://learn.microsoft.com/power-apps/maker/canvas-apps/get-started-create-from-data"
      ],
      [
        "Crear Canvas a partir de Dataverse",
        "https://learn.microsoft.com/power-apps/maker/canvas-apps/data-platform-create-app-scratch"
      ],
      [
        "Crear Model-driven desde una solución",
        "https://learn.microsoft.com/power-apps/maker/model-driven-apps/create-model-driven-app"
      ]
    ]
  },
  {
    "id": "03-05",
    "revision": 2,
    "cl": 3,
    "title": "Alerta automática de stock",
    "slides": "96–105, 108, 112–114",
    "time": "15 min · 19:10–19:25 BO",
    "kind": "Demo principal",
    "portal": "flows",
    "nodes": [
      [
        "Power Apps",
        "Modificar stock"
      ],
      [
        "Dataverse",
        "Trigger: actualizar"
      ],
      [
        "Condición",
        "StockActual ≤ StockMinimo"
      ],
      [
        "Outlook",
        "Sí: alerta · No: omitir"
      ]
    ],
    "branch": true,
    "verification": "Prueba docente del 29/12/2026: se recibió el correo de reposición M014 con stock actual 5 y mínimo 8 (captura de Outlook). Falta confirmar la rama negativa y el historial de ejecución. No se incluyen capturas con identidades o información del tenant.",
    "downloads": [
      [
        "Descargar Excel de mercadería (si aún no tienes la tabla)",
        "datos/Mercaderia_PL900.xlsx"
      ]
    ],
    "steps": [
      [
        "0–2 min · Reutilizar la tabla de la demo 03-04",
        "Abre Power Apps en {{ENTORNO}} (Labs en la prueba docente). Verifica que existe Agricultural Inventory Item (puede mostrarse en plural) y la aplicación basada en modelo PL900 - Gestión de Mercadería. Confirma que M014 Aceite lubricante 5 L tiene StockActual y StockMinimo numéricos; el mínimo de la prueba es 8. No vuelvas a importar Excel ni crees otra tabla si ya existe."
      ],
      [
        "2–4 min · Elegir el entorno y crear el flujo",
        "Abre make.powerautomate.com con la misma cuenta y selecciona {{ENTORNO}} arriba a la derecha, no el entorno predeterminado si la tabla está en Labs. Crear → Flujo de nube automatizado. Nombre: PL900 - Alerta de Stock (agrega un sufijo si compartes entorno). Selecciona Microsoft Dataverse → Cuando se agrega, modifica o elimina una fila → Crear."
      ],
      [
        "Elegir el diseñador",
        "Si Tipo de cambio, Nombre de tabla o Ámbito no muestran opciones en el diseñador nuevo, desactiva Nuevo diseñador arriba a la derecha. En la prueba docente, el diseñador clásico mostró los desplegables correctamente. Si tampoco aparecen, revisa la conexión de Dataverse en Conexiones y autentícate con la cuenta autorizada; no cambies el entorno ni importes otra vez."
      ],
      [
        "4–5 min · Configurar el desencadenador",
        "Tipo de cambio: Actualizar (equivale a Modificado). Nombre de tabla: Agricultural Inventory Items o el nombre real de la tabla importada. Ámbito: Organización únicamente en entorno personal/aislado autorizado, como Labs en esta prueba; si compartes entorno y la tabla permite propiedad usuario/equipo, selecciona Usuario para tus propios registros. Seleccionar columnas y Filtrar filas: vacíos para la demo. Verifica que los permisos Dataverse permiten el desencadenador."
      ],
      [
        "5–7 min · Crear condición",
        "En el diseñador clásico pulsa + Nuevo paso → Control → Condición. En izquierda elige StockActual de Contenido dinámico; operador: es menor o igual que; en derecha elige StockMinimo de Contenido dinámico. No escribas los nombres de columnas como texto. La condición compara ambos valores numéricos de la fila actualizada."
      ],
      [
        "7–10 min · Configurar En caso positivo",
        "Dentro del recuadro verde, Agregar una acción → Office 365 Outlook → Enviar un correo electrónico (V2). Para: tu propio buzón de prueba autorizado. Asunto: PL900 - Alerta de stock bajo. Pega la plantilla del cuerpo y sustituye cada marcador por el contenido dinámico de Dataverse (Producto, Codigo, StockActual, StockMinimo). Si no hay buzón disponible, usa Operaciones de datos → Componer como alternativa, sin afirmar que se envió correo.",
        [
          [
            "Asunto",
            "PL900 - Alerta de stock bajo"
          ],
          [
            "Cuerpo (reemplazar marcadores por contenido dinámico)",
            "Se requiere reposición de mercadería.\n\nProducto: [Producto]\nCódigo: [Codigo]\nStock actual: [StockActual]\nStock mínimo: [StockMinimo]\n\nSolicitar reposición al departamento de compras."
          ]
        ]
      ],
      [
        "En caso negativo y guardar",
        "Deja vacía la rama roja. Guarda el flujo y confirma que está activado (publica si tu diseñador lo solicita). No agregues acciones que modifiquen la misma fila; podrían volver a disparar el flujo. Con columnas sin filtrar, cualquier actualización de la fila puede dispararlo; la condición vuelve a evaluar el stock y puede repetir alertas mientras siga bajo."
      ],
      [
        "10–12 min · Prueba positiva desde Power Apps",
        "En Power Automate pulsa Probar → Manualmente → Probar, para esperar un evento nuevo. En otra pestaña abre Power Apps → Aplicaciones → PL900 - Gestión de Mercadería → Reproducir. Busca M014 Aceite lubricante 5 L. Cambia StockActual a 5 (si ya es 5, pon primero 15 y guarda, luego vuelve a 5). Mantén StockMinimo = 8. Guarda. La actualización inicia el flujo automáticamente; no se ejecuta un botón manual en Power Apps."
      ],
      [
        "12–13 min · Comprobar Outlook e historial",
        "Regresa al flujo, abre su historial y revisa el trigger, la condición verdadera y la acción de correo correcta; luego abre tu buzón. La alerta debe indicar Producto Aceite lubricante 5 L, Código M014, Stock actual 5, Stock mínimo 8. El docente recibió este correo el 29/12/2026."
      ],
      [
        "13–15 min · Prueba negativa y cierre",
        "Vuelve a M014 y guarda StockActual = 15, StockMinimo = 8. Confirma que el flujo se ejecuta pero la condición es falsa y la acción Outlook queda omitida; no debe llegar un nuevo correo de esa ejecución. Anota ambas evidencias. Si quieres reforzar el límite, prueba 8 = 8: también alerta. Restaura el dato de prueba cuando corresponda y desactiva el flujo si no lo necesitas."
      ]
    ],
    "checks": [
      "La misma tabla de mercadería alimenta Canvas, Model-driven y Power Automate; no hay duplicación de datos.",
      "M014: 5 ≤ 8, condición verdadera y correo recibido (evidencia docente del 29/12/2026).",
      "M014: 15 > 8, condición falsa y correo omitido (prueba de cierre pendiente de confirmar).",
      "Se revisa el historial y se explica la diferencia entre probar un flujo y dispararlo mediante un evento real."
    ],
    "fallback": "Si los desplegables están vacíos, cambia al diseñador clásico; revisa cuenta, entorno y conexión Dataverse si persiste. Si no se dispara el flujo, revisa estado activo, permisos del registro y del desencadenador, y que realmente guardaste una actualización después de activar. Si no hay licencia/conector premium, utiliza un flujo instantáneo con dos entradas numéricas y Componer para enseñar la condición; no lo presentes como ejecución real de Dataverse.",
    "links": [
      [
        "Desencadenador de Dataverse",
        "https://learn.microsoft.com/power-automate/dataverse/create-update-delete-trigger"
      ],
      [
        "Administrar conexiones",
        "https://learn.microsoft.com/power-automate/add-manage-connections"
      ],
      [
        "Power Automate",
        "https://make.powerautomate.com/"
      ]
    ],
    "copy": [
      [
        "Pruebas de M014 (no crear filas nuevas)",
        "Positiva | Aceite lubricante 5 L | M014 | StockActual=5 | StockMinimo=8 | Correo\nNegativa | Aceite lubricante 5 L | M014 | StockActual=15 | StockMinimo=8 | Sin correo\nLímite opcional | M014 | StockActual=8 | StockMinimo=8 | Correo"
      ]
    ]
  },
  {
    "id": "03-06",
    "revision": 2,
    "cl": 3,
    "title": "Flujo instantáneo · Aprobación de compra",
    "slides": "103, 106, 112–114",
    "time": "15 min · demo opcional",
    "kind": "Demo opcional",
    "portal": "flows",
    "nodes": [
      [
        "Disparador manual",
        "Producto, cantidad, importe"
      ],
      [
        "Aprobaciones",
        "Iniciar y esperar"
      ],
      [
        "Outlook / aprobaciones",
        "Decisión humana"
      ],
      [
        "Historial",
        "Resultado"
      ]
    ],
    "branch": true,
    "verification": "Prueba docente del 29/12/2026 en Labs: se observó la ejecución En espera y se recibió la solicitud de aprobación en Outlook. Los marcadores del cuerpo aparecieron como texto literal; sustituirlos por contenido dinámico. La respuesta final y ambas ramas opcionales no están verificadas.",
    "steps": [
      [
        "0–2 min · Crear un flujo instantáneo",
        "Abre Power Automate en {{ENTORNO}}. Crear → Flujo de nube instantáneo (no automatizado). Nombre: PL900 - Aprobacion de Compra. Selecciona Desencadenar un flujo manualmente → Crear. Deja intacto el flujo de alerta de stock. Usa tu cuenta de prueba y no crees otra tabla de solicitudes."
      ],
      [
        "2–4 min · Agregar entradas",
        "Abre el desencadenador y pulsa Agregar una entrada tres veces: Texto → Producto; Número → Cantidad; Número → ImporteARS. Estas entradas representan una solicitud de compra de prueba. No se leen automáticamente de Dataverse."
      ],
      [
        "4–8 min · Configurar aprobación",
        "Agrega una acción del conector Aprobaciones → Iniciar y esperar una aprobación. Tipo: Aprobar/Rechazar - Primero en responder. Título: PL900 - Solicitud de compra. Asignado a: tu propio correo autorizado en el tenant. Notificaciones: Sí, si aparece. En Detalles pega la plantilla y elimina los marcadores [Producto], [Cantidad] e [ImporteARS], sustituyéndolos por los tres tokens desde Contenido dinámico del desencadenador manual.",
        [
          [
            "Título",
            "PL900 - Solicitud de compra"
          ],
          [
            "Detalles (sustituir cada marcador por token dinámico)",
            "Solicitud de reposición de mercadería\n\nProducto: [Producto]\nCantidad solicitada: [Cantidad]\nImporte ARS: [ImporteARS]\n\nMotivo: reposición de inventario.\nPor favor, aprobar o rechazar la solicitud."
          ]
        ]
      ],
      [
        "8–10 min · Probar la solicitud",
        "Guarda o publica. Probar → Manualmente → Ejecutar flujo (también desde Mis flujos → Ejecutar). Introduce Producto = Aceite lubricante 5 L; Cantidad = 10; ImporteARS = 243000. El monto es un dato ficticio para la prueba (10 × 24300). Verifica que la acción queda En espera: eso es normal, porque espera respuesta humana."
      ],
      [
        "10–13 min · Recibir y decidir",
        "Abre Outlook y busca PL900 - Solicitud de compra, o Power Automate → Aprobaciones → Recibidas. Confirma que llegó el correo con producto, cantidad e importe reales; si aparecen marcadores literales, vuelve a editar y usa contenido dinámico. Selecciona Approve/Aprobar, escribe un comentario de prueba y pulsa Submit/Enviar. También puedes rechazar en una ejecución distinta. No dejes aprobaciones de prueba pendientes."
      ],
      [
        "13–15 min · Revisar resultado",
        "Regresa a Power Automate y revisa el historial; tras responder, el estado debe cambiar de En espera a Correcto y mostrar la salida Resultado (Outcome). La recepción del correo es evidencia de notificación, no prueba de aprobación completada. Para PL-900 basta con demostrar recepción, espera y decisión; no hace falta crear otro flujo."
      ],
      [
        "Extensión opcional · Notificar el resultado",
        "Si queda tiempo, agrega Control → Condición después de aprobación. Izquierda: Resultado (Outcome) de Aprobaciones; operador: es igual a; derecha: Approve. En rama verdadera envía un correo de prueba con asunto Compra aprobada; en falsa, Compra rechazada. Ejecuta pruebas separadas y verifica el resultado. No es necesario para el alcance principal ni modifica una tabla."
      ]
    ],
    "checks": [
      "El flujo instantáneo se inicia por decisión del usuario, no por evento en Dataverse.",
      "La solicitud llega a Outlook y la ejecución queda En espera (evidencia docente).",
      "Los datos de entrada deben llegar como valores, no marcadores literales (corrección pendiente de confirmar).",
      "El historial debe mostrar la respuesta humana, tras enviar el formulario (pendiente de validar)."
    ],
    "fallback": "Si la acción permanece En espera, responde en Outlook o Aprobaciones → Recibidas; comprueba el destinatario y que sea una cuenta válida. Si el servicio no está aprovisionado o los permisos/licencias no permiten aprobar, muestra la ejecución previa y explica el proceso sin afirmar que la aprobación terminó.",
    "links": [
      [
        "Introducción a las aprobaciones",
        "https://learn.microsoft.com/power-automate/get-started-approvals"
      ],
      [
        "Diferencias entre acciones de aprobación",
        "https://learn.microsoft.com/troubleshoot/power-platform/power-automate/approvals/differences-between-flow-approval-actions"
      ]
    ],
    "copy": [
      [
        "Datos de prueba",
        "Producto: Aceite lubricante 5 L\nCantidad: 10\nImporteARS: 243000"
      ],
      [
        "Comentario de aprobación (solo prueba)",
        "Compra autorizada para reposición de inventario."
      ]
    ]
  },
  {
    "id": "03-07",
    "revision": 2,
    "cl": 3,
    "title": "Flujo programado · Reporte diario de inventario",
    "slides": "103, 109, 112–114",
    "time": "10 min · demo opcional",
    "kind": "Demo opcional",
    "portal": "flows",
    "nodes": [
      [
        "Recurrence",
        "Cada día · 08:00"
      ],
      [
        "Dataverse",
        "Enumerar filas · hasta 20"
      ],
      [
        "Operaciones de datos",
        "Crear tabla HTML"
      ],
      [
        "Outlook",
        "Un correo con la tabla"
      ]
    ],
    "verification": "El docente configuró el flujo 03-07 en Labs el 29/12/2026 y comunicó que terminó la demo. La captura muestra la acción de correo y el token Output disponible. No se verificó de forma independiente el correo recibido ni el historial; validar ambos en la siguiente reproducción.",
    "downloads": [
      [
        "Descargar Excel de mercadería (si aún no tienes la tabla)",
        "datos/Mercaderia_PL900.xlsx"
      ]
    ],
    "steps": [
      [
        "0–2 min · Crear flujo programado",
        "En {{ENTORNO}}, Crear → Flujo de nube programado (no automatizado). Nombre: PL900 - Reporte Diario de Inventario. Frecuencia Día, intervalo 1; configura 08:00 en zona horaria de Bolivia (UTC-4) o la zona de práctica que corresponda. Selecciona fecha de inicio adecuada y confirma la periodicidad en Recurrence. No habilites recurrencia frecuente en un entorno compartido."
      ],
      [
        "2–4 min · Enumerar filas de Dataverse",
        "Agrega Microsoft Dataverse → Enumerar filas (Listar filas / List rows). Selecciona Agricultural Inventory Items, o el nombre visible de la tabla de mercadería importada en 03-04. Seleccionar columnas y Filtrar filas: vacíos en esta demo de datos ficticios. Recuento de filas: 20 (máximo, no garantía de 20). Si los desplegables están vacíos, usa diseñador clásico o revisa conexión y entorno. No crees otra tabla."
      ],
      [
        "4–6 min · Crear tabla HTML",
        "Agrega Operaciones de datos → Crear tabla HTML. Desde: selecciona value de Enumerar filas desde Contenido dinámico; puede mostrarse como lista de elementos. No escribas value como texto ni selecciones un campo de una sola fila. Columnas: Automático para la primera prueba: incluye campos técnicos, por eso usa solo datos de práctica autorizados."
      ],
      [
        "6–8 min · Enviar correo",
        "Agrega Office 365 Outlook → Enviar correo electrónico (V2). Para: tu propio buzón de prueba. Asunto: PL900 - Reporte Diario de Inventario. Escribe la plantilla en Cuerpo, coloca el cursor al final y selecciona Output (Salida) de Crear tabla HTML desde contenido dinámico. No uses tokens individuales de Enumerar filas (podrían causar un bucle de correos). Si el conector muestra opción Is HTML, actívala; en V2 el cuerpo admite HTML.",
        [
          [
            "Asunto",
            "PL900 - Reporte Diario de Inventario"
          ],
          [
            "Cuerpo (al final insertar el token Output)",
            "Buenos días,\n\nAdjunto el reporte diario de existencias de mercadería.\n\nInventario actualizado:"
          ]
        ]
      ],
      [
        "8–10 min · Publicar y probar",
        "Guarda/publica; Probar → Manualmente → Ejecutar flujo. Si la prueba manual no está disponible, programa una única ejecución de prueba para una hora próxima, verifica y desactiva. No es necesario esperar al día siguiente. Revisa historial de Recurrence → Enumerar filas → Crear tabla HTML → Enviar correo: todas deben terminar correctamente. Comprueba en Outlook que llegó un solo mensaje con el conjunto de mercadería, no uno por fila."
      ],
      [
        "Cerrar la demo y mejora opcional",
        "Desactiva el flujo programado al terminar (Mis flujos → Desactivar) para evitar correos diarios. Opcionalmente personaliza columnas de Crear tabla HTML: Producto, Codigo, StockActual y StockMinimo. Verifica los nombres lógicos reales de esa tabla en Dataverse antes de usar expresiones item(); no inventes prefijos ni nombres. Si el diseñador genera un bucle al elegir el token de una fila, vuelve a usar el array value y mapea con el elemento actual. No envíes campos técnicos o datos reales a destinatarios externos."
      ]
    ],
    "checks": [
      "Se demuestra el disparador por periodicidad frente a un trigger manual o un evento de actualización.",
      "La salida value contiene hasta 20 filas de mercadería; HTML recibe el array.",
      "El destinatario recibe un solo mensaje con tabla (comprobar correo e historial).",
      "La recurrencia se desactiva tras la prueba."
    ],
    "fallback": "Si falla Enumerar filas, revisa la conexión, licencia/permiso Dataverse, tenant y tabla. Si no hay buzón, usa Componer con la salida HTML y revisa el historial, sin afirmar que se envió correo. Verifica que usas el Output de Crear tabla HTML y no el token de una fila dentro de un bucle.",
    "links": [
      [
        "Flujos programados",
        "https://learn.microsoft.com/power-automate/run-scheduled-tasks"
      ],
      [
        "Enumerar filas de Dataverse",
        "https://learn.microsoft.com/power-automate/dataverse/list-rows"
      ],
      [
        "Operaciones de datos · Crear tabla HTML",
        "https://learn.microsoft.com/power-automate/data-operations"
      ]
    ]
  },
  {
    "id": "03-LAB",
    "cl": 3,
    "title": "Laboratorio individual: cinco procesos empresariales",
    "slides": "96–115",
    "time": "35 min · 19:25–20:00 BO",
    "kind": "Lab individual",
    "portal": "flows",
    "nodes": [
      [
        "Alumno",
        "Elegir perfil"
      ],
      [
        "Tabla privada",
        "Dos pruebas nuevas"
      ],
      [
        "Condición",
        "Regla del área"
      ],
      [
        "Historial",
        "Evidencia positiva y negativa"
      ]
    ],
    "prep": true,
    "variants": [
      [
        "Contabilidad · Facturas",
        "ImporteARS ≥ 50000",
        "75000 / 15000",
        "Revisión de facturas"
      ],
      [
        "Agro · Insumos",
        "ImporteARS ≥ 50000",
        "90000 / 25000",
        "Compra de insumos"
      ],
      [
        "Logística · Stock",
        "StockActual menor o igual que StockMinimo (ambos enteros dinámicos)",
        "3/5 y 10/5",
        "Alerta de reposición"
      ],
      [
        "Administración · Escalación",
        "Prioridad igual a Alta (texto)",
        "Alta / Normal",
        "Solicitud urgente"
      ],
      [
        "Contabilidad · Rendiciones",
        "ImporteARS ≥ 50000",
        "55000 / 15000",
        "Revisión de rendiciones"
      ]
    ],
    "steps": [
      [
        "0–7 min · Preparar",
        "Verifica tu cuenta, selecciona {{ENTORNO}} y tu tabla propia precreada con sufijo. Elige una variante. Si la tabla es compartida, usa propietario usuario/equipo, ámbito Usuario y pruebas propias; no copies conectores de otros."
      ],
      [
        "7–16 min · Crear",
        "Crea un flujo automatizado Dataverse → agregado con ámbito Usuario. Añade una condición según tu variante y un Componer en la rama verdadera (correo opcional al buzón propio)."
      ],
      [
        "16–28 min · Probar",
        "Guarda, activa y crea dos filas nuevas con los valores de la variante. Comprueba ambas ejecuciones y documenta la regla y la evidencia de rama verdadera y falsa."
      ],
      [
        "28–35 min · Explicar",
        "Muestra capturas del trigger y ambas ramas, explica qué pasaría si cambias el tipo a Modificado y qué rol o política podría bloquear el flujo."
      ]
    ],
    "checks": [
      "Existe una ejecución válida de cada rama.",
      "El alumno explica qué cambia entre su proceso y el de otro sector.",
      "El flujo de demostración no contiene correos ni registros reales."
    ],
    "fallback": "Si falta preconfiguración o licencia, realiza la variante con un flujo instantáneo manual: entradas número/texto → condición → Componer; no afirmar que es un disparador Dataverse. Si solo se permite observar, explica y registra ambas decisiones con el simulador lógico.",
    "links": [
      [
        "Lab oficial 4 (referencia)",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab4_Create_flow.html"
      ]
    ]
  },
  {
    "id": "04-01",
    "cl": 4,
    "title": "Agente empresarial con conocimiento RAG",
    "slides": "116–122, 129–130",
    "time": "20 min · 18:40–19:00 BO",
    "kind": "Demo principal",
    "portal": "agents",
    "nodes": [
      [
        "Usuario",
        "Pregunta"
      ],
      [
        "Copilot Studio",
        "Orquestación"
      ],
      [
        "Conocimiento",
        "Política ficticia"
      ],
      [
        "Respuesta",
        "Fundamentada o no disponible"
      ]
    ],
    "steps": [
      [
        "Crear agente",
        "En copilotstudio.microsoft.com, selecciona {{ENTORNO}}. Si hay licencia/capacidad autorizada, crea un agente desde la descripción o blanco. Nombre: PL900-Asistente-<sufijo>. Usa las instrucciones copiables."
      ],
      [
        "Agregar conocimiento",
        "En Conocimiento o Build → Knowledge, agrega el archivo Politica_Operativa_PL900.txt si el tipo está admitido. Alternativa: guarda el texto en Word .docx y súbelo o usa biblioteca SharePoint de prueba autorizada. Espera estado Listo/Ready (prepara antes)."
      ],
      [
        "Configurar límites",
        "Indica que use la política proporcionada y diga cuando no encuentre evidencia. Deshabilita web/conocimiento general si la experiencia permite ese ajuste; si no, prueba los límites mediante instrucciones. No uses documentos reales ni habilites canales externos."
      ],
      [
        "Probar tres preguntas",
        "En el chat de prueba pregunta monto, logística y tema fuera de alcance (ver datos de prueba). Verifica que las respuestas coincidan con política, que reconozca ausencia de información y muestre referencia/fuente si la experiencia la ofrece."
      ],
      [
        "Explicar RAG y evaluación",
        "Recuperación → contexto → generación. No equivale a entrenamiento del modelo ni garantiza ausencia de error. Registra cada pregunta y respuesta esperada. No publicar: usar solo chat de prueba."
      ]
    ],
    "checks": [
      "El límite 50000 ARS se obtiene de la política, no de memoria.",
      "Responde qué hacer ante mercadería dañada.",
      "No inventa pasos para el tema no documentado; si falla, corrige instrucciones y vuelve a probar."
    ],
    "fallback": "Si la carga aún procesa, licencia/política no permite crear, muestra el agente previamente preparado o una demostración guiada de recuperación manual. No contrates capacidad ni publiques automáticamente.",
    "links": [
      [
        "Agregar conocimiento",
        "https://learn.microsoft.com/microsoft-copilot-studio/knowledge-add-existing-copilot"
      ],
      [
        "Archivos de conocimiento",
        "https://learn.microsoft.com/microsoft-copilot-studio/nlu-documents"
      ]
    ],
    "copy": [
      [
        "Instrucciones del agente",
        "Eres un asistente de gestión empresarial ficticia. Responde en español utilizando únicamente la política de práctica disponible. Menciona la fuente cuando sea posible. No inventes importes, autorizaciones, plazos ni procedimientos. Si la política no cubre la pregunta, indica que no dispones de información verificada y remite al responsable. Nunca solicites contraseñas ni datos personales. No apruebes solicitudes."
      ],
      [
        "Preguntas de prueba",
        "¿Desde qué importe requiere revisión una solicitud?\n¿Qué hago si llega mercadería dañada?\n¿Cuál es el plazo de pago de una factura internacional?"
      ]
    ]
  },
  {
    "id": "04-02",
    "cl": 4,
    "title": "Agente con herramienta de flujo",
    "slides": "123, 126",
    "time": "12 min · respaldo preconfigurado",
    "kind": "Demo opcional",
    "portal": "agents",
    "nodes": [
      [
        "Usuario",
        "¿Revisión para 75000?"
      ],
      [
        "Copilot Studio",
        "Selecciona herramienta"
      ],
      [
        "Flujo del agente",
        "Entrada importe → condición"
      ],
      [
        "Respuesta al agente",
        "Revisión requerida / normal"
      ]
    ],
    "steps": [
      [
        "Agregar herramienta",
        "En tu agente de prueba en {{ENTORNO}} ve a Herramientas → Añadir herramienta → Flujo del agente (o Workflow en la experiencia nueva). Comprueba permisos y licencia. Se añade el trigger Cuando un agente llama al flujo y la acción Responder al agente."
      ],
      [
        "Configurar entrada y resultado",
        "Añade entrada de tipo Número llamada importeARS. Agrega acción Inicializar variable texto resultado. Condición: importeARS mayor o igual a 50000; si sí, Establecer variable resultado = Revisión requerida; si no, resultado = Proceso normal."
      ],
      [
        "Responder y publicar el flujo",
        "En Responder al agente agrega salida de texto resultado con la variable. Verifica respuesta síncrona (respuesta asíncrona desactivada si aparece). Guarda y publica solo el flujo de práctica, no el agente ni canales. Agrega la herramienta al agente y describe su uso para clasificar un importe ficticio."
      ],
      [
        "Probar",
        "Preguntas: ¿Una compra de 75000 requiere revisión? ¿Y una de 15000? Confirma que se invoca la herramienta en el chat de prueba y que el resultado coincide. No se crea ni aprueba ningún registro."
      ]
    ],
    "checks": [
      "75000 devuelve Revisión requerida; 15000 devuelve Proceso normal.",
      "Se distingue respuesta fundamentada por documento de resultado determinista de una herramienta.",
      "Solo se invoca una operación sin efectos secundarios."
    ],
    "fallback": "Si el flujo de agente no está habilitado, proyecta el flujo equivalente instantáneo de Power Automate y la arquitectura conceptual. No asegures que está conectado al agente.",
    "links": [
      [
        "Crear flujo como herramienta",
        "https://learn.microsoft.com/power-virtual-agents/advanced-flow-create"
      ],
      [
        "Agregar flujo al agente",
        "https://learn.microsoft.com/power-virtual-agents/flow-agent"
      ]
    ],
    "copy": [
      [
        "Descripción de herramienta",
        "Clasifica el importe ficticio de una compra según la política de revisión: a partir de 50000 ARS requiere revisión. Devuelve solo el resultado; no autoriza pagos ni cambia registros."
      ]
    ]
  },
  {
    "id": "04-LAB",
    "cl": 4,
    "title": "Laboratorio individual: agentes por sector",
    "slides": "116–132",
    "time": "50 min · 19:00–19:50 BO",
    "kind": "Lab individual",
    "portal": "agents",
    "nodes": [
      [
        "Alumno",
        "Elegir área"
      ],
      [
        "Agente",
        "Instrucciones"
      ],
      [
        "Política ficticia",
        "Fuente de conocimiento"
      ],
      [
        "Evaluación",
        "3 preguntas con evidencia"
      ]
    ],
    "variants": [
      [
        "Contabilidad · Facturas",
        "¿Qué documentos exige una factura?",
        "Código, proveedor, importe y comprobante",
        "¿Cómo se declara el IVA?"
      ],
      [
        "Agro · Compras",
        "¿Cuándo se revisa la compra de insumos?",
        "A partir de 50000 ARS",
        "¿Cuál es el precio del trigo hoy?"
      ],
      [
        "Logística · Stock",
        "¿Cuándo debo alertar por stock?",
        "Stock actual ≤ mínimo",
        "¿Qué camión llegará hoy?"
      ],
      [
        "Administración · Solicitudes",
        "¿Cuándo debo escalar una solicitud?",
        "Prioridad Alta por impacto operativo",
        "¿Quién está de vacaciones?"
      ],
      [
        "Contabilidad · Rendiciones",
        "¿Qué presento para rendir gastos?",
        "Motivo, importe y comprobante",
        "¿Qué retención fiscal aplica?"
      ]
    ],
    "steps": [
      [
        "0–10 min · Diseñar",
        "Elige un perfil, define propósito y nombre único PL900-Agente-<sufijo>. Confirma cuenta, licencia y {{ENTORNO}}."
      ],
      [
        "10–20 min · Conocimiento",
        "Crea agente, agrega política ficticia con estado listo. Si no hay archivo admitido, usa .docx de práctica o SharePoint autorizado. Copia instrucciones de la demo 04-01 y adapta el área."
      ],
      [
        "20–35 min · Evaluar",
        "Prueba la pregunta de tu sector y la pregunta fuera de alcance. Agrega una tercera pregunta reformulada o una que fuerce inventar un plazo. Compara contra el texto."
      ],
      [
        "35–45 min · Refinar",
        "Si el agente inventa, ajusta instrucciones y vuelve a probar. Si hay acceso a evaluación, registra las preguntas y resultados; si no, usa una tabla de evaluación manual."
      ],
      [
        "45–50 min · Entregar",
        "Comparte 3 resultados de prueba, fuente usada y límites. No publiques a Teams ni a sitios externos. Explica cuándo necesitarías herramienta o aprobación humana."
      ]
    ],
    "checks": [
      "Dos respuestas verificables y una negativa/derivación evaluadas.",
      "El agente no recoge información sensible ni toma decisiones de pago.",
      "El alumno explica diferencias entre conocimiento, herramienta y flujo."
    ],
    "fallback": "Si no es posible crear agentes, trabaja por parejas con el agente docente y un registro de pruebas manual. No excedas licencia/capacidad.",
    "links": [
      [
        "Evaluar agentes",
        "https://learn.microsoft.com/microsoft-copilot-studio/analytics-overview"
      ]
    ]
  }
];
const legacyDemos = [
  {
    "id": "m0-0",
    "cl": 1,
    "title": "Validación de acceso inicial",
    "time": "10 min",
    "kind": "Práctica complementaria",
    "portal": "apps",
    "legacy": true,
    "legacyModule": "m0",
    "legacyIndex": 0,
    "nodes": [
      [
        "Microsoft Entra",
        "Cuenta de alumno"
      ],
      [
        "Entorno LABS",
        "Selección y roles"
      ],
      [
        "Dataverse y makers",
        "Prueba de acceso"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Abre una ventana privada e inicia sesión con la cuenta entregada por el instructor. No compartas la contraseña."
      ],
      [
        "Paso 2",
        "Abre make.powerapps.com y verifica el usuario de la esquina superior."
      ],
      [
        "Paso 3",
        "Abre el selector de entorno y elige el nombre indicado en Configuración del lab."
      ],
      [
        "Paso 4",
        "En el menú, verifica que puedes abrir Tablas y Aplicaciones. Si no aparecen, registra el mensaje exacto y consulta al instructor."
      ],
      [
        "Paso 5",
        "Abre Power Automate y comprueba que se selecciona el mismo entorno."
      ]
    ],
    "checks": [
      "Se ve el entorno LABS y se puede acceder a Tablas y Aplicaciones. No crear aún recursos compartidos."
    ],
    "fallback": "Si pide una licencia premium, MFA o cambio de contraseña, no desactives controles; avisa al instructor.",
    "legacyData": false
  },
  {
    "id": "m2-0",
    "cl": 1,
    "title": "tablas y relaciones",
    "time": "30 min",
    "kind": "Práctica complementaria",
    "portal": "apps",
    "legacy": true,
    "legacyModule": "m2",
    "legacyIndex": 0,
    "nodes": [
      [
        "Clientes",
        "1 cliente"
      ],
      [
        "Solicitudes",
        "N solicitudes · lookup Cliente"
      ],
      [
        "Categorías",
        "1 categoría → N solicitudes"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "En Power Apps selecciona el entorno {{ENTORNO}} y abre Soluciones. Crea una solución nueva con nombre único: PL900 + tu inicial y número."
      ],
      [
        "Paso 2",
        "Dentro de la solución, crea tres tablas personalizadas: Clientes, Categorías y Solicitudes. Añade un prefijo o sufijo único por alumno. Usa una columna de nombre principal de texto."
      ],
      [
        "Paso 3",
        "Para Clientes: crea CódigoCliente (texto), Nombre (columna principal) y Correo (correo electrónico). Para Categorías: CódigoCategoria (texto) y Nombre."
      ],
      [
        "Paso 4",
        "En Solicitudes crea Titulo (nombre principal), CodigoSolicitud (texto), Prioridad (Choice: Baja, Media, Alta), Estado (Choice: Nueva, En curso, Cerrada) y FechaSolicitud (Date only)."
      ],
      [
        "Paso 5",
        "Crea dos columnas de búsqueda en Solicitudes hacia Clientes y Categorías. Publica o guarda según el portal."
      ],
      [
        "Paso 6",
        "Abre la vista de relaciones para verificar que las dos búsquedas representan relaciones N:1."
      ]
    ],
    "checks": [
      "Las tres tablas están en tu propia solución; Solicitudes tiene dos columnas de búsqueda y opciones de estado."
    ],
    "fallback": "No modifiques tablas estándar ni tablas de otros alumnos. Si no puedes crear una tabla, verifica rol System Customizer y derechos del entorno.",
    "legacyData": true
  },
  {
    "id": "m2-1",
    "cl": 1,
    "title": "carga y relaciones con datos ficticios",
    "time": "40 min",
    "kind": "Práctica complementaria",
    "portal": "apps",
    "legacy": true,
    "legacyModule": "m2",
    "legacyIndex": 1,
    "nodes": [
      [
        "Clientes",
        "1 cliente"
      ],
      [
        "Solicitudes",
        "N solicitudes · lookup Cliente"
      ],
      [
        "Categorías",
        "1 categoría → N solicitudes"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Descarga los tres CSV de la sección Recursos de datos. Ábrelos en Excel y guárdalos como .xlsx si el asistente de importación requiere Excel."
      ],
      [
        "Paso 2",
        "Importa primero las filas de Clientes y Categorías mediante el asistente de datos disponible; si no aparece, agrega las filas manualmente desde Editar datos."
      ],
      [
        "Paso 3",
        "Importa las solicitudes como texto y fechas, sin asumir que el CSV relaciona registros automáticamente. Ajusta los tipos y columnas del mapeo."
      ],
      [
        "Paso 4",
        "Abre tres solicitudes y selecciona manualmente el cliente y la categoría mediante los lookups. Conserva nombres o códigos ficticios."
      ],
      [
        "Paso 5",
        "Crea una vista que filtre Estado = Nueva y ordene por FechaSolicitud; añade una regla de negocio simple para exigir Prioridad cuando el campo esté disponible."
      ],
      [
        "Paso 6",
        "Prueba un registro nuevo: confirma que los lookups ofrecen valores existentes y que el registro aparece en la vista."
      ]
    ],
    "checks": [
      "Al menos 3 clientes, 3 categorías y 3 solicitudes con referencias correctas; vista Nueva funcional."
    ],
    "fallback": "Si importación no está disponible, captura manualmente las tres filas y explica el mapeo. La relación se valida con la búsqueda, no con el texto importado.",
    "legacyData": true
  },
  {
    "id": "m3-0",
    "cl": 2,
    "title": "inspección del entorno",
    "time": "15 min",
    "kind": "Práctica complementaria",
    "portal": "admin",
    "legacy": true,
    "legacyModule": "m3",
    "legacyIndex": 0,
    "nodes": [
      [
        "Identidad",
        "Entra ID · licencia"
      ],
      [
        "Roles y DLP",
        "Acceso + combinación de conectores"
      ],
      [
        "ALM",
        "Dev → test → producción"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "El instructor abre Power Platform Admin Center y muestra el entorno {{ENTORNO}} sin cambiar el grupo de seguridad existente."
      ],
      [
        "Paso 2",
        "Identifica tipo, región, estado y si está administrado. Muestra el concepto de seguridad a través del equipo o de un usuario de prueba."
      ],
      [
        "Paso 3",
        "En Dataverse, diferencia Basic User, Environment Maker y System Customizer de un rol administrativo."
      ],
      [
        "Paso 4",
        "Abre la sección de políticas de datos en modo lectura; explica conectores Business, Non-business y Blocked."
      ],
      [
        "Paso 5",
        "Vuelve a Soluciones y muestra el concepto de solución no administrada de desarrollo y administrada para distribución."
      ]
    ],
    "checks": [
      "El alumno explica por qué tener una licencia no significa ser administrador, y por qué una política DLP puede bloquear un flujo."
    ],
    "fallback": "Si no tienes permisos para el centro de administración, usa la explicación del instructor; no solicites Global Administrator.",
    "legacyData": false
  },
  {
    "id": "m4-0",
    "cl": 2,
    "title": "app canvas de solicitudes",
    "time": "50 min",
    "kind": "Práctica complementaria",
    "portal": "apps",
    "legacy": true,
    "legacyModule": "m4",
    "legacyIndex": 0,
    "nodes": [
      [
        "Dataverse",
        "Clientes · Solicitudes · Categorías"
      ],
      [
        "Canvas",
        "Captura visual"
      ],
      [
        "Model-driven",
        "Vistas, formularios y seguimiento"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "En tu solución, crea una aplicación de lienzo en formato teléfono. Si existe opción iniciar desde Dataverse, úsala; en otro caso agrega la tabla Solicitudes como origen de datos."
      ],
      [
        "Paso 2",
        "Inserta una galería vertical y vincula Items a la tabla propia de Solicitudes. Selecciona Titulo y Estado como campos visibles."
      ],
      [
        "Paso 3",
        "Inserta un formulario de edición, vincula DataSource a la tabla propia y Item a la selección de galería. Agrega Titulo, Prioridad, Estado y Cliente."
      ],
      [
        "Paso 4",
        "Configura botones Nuevo, Guardar y Cancelar con NewForm, SubmitForm y ResetForm. Cambia los nombres reales de controles en las fórmulas de ejemplo."
      ],
      [
        "Paso 5",
        "Ejecuta la app con Play, crea y guarda una solicitud ficticia, comprueba que aparece en la galería."
      ],
      [
        "Paso 6",
        "Guarda y publica la versión de tu app. No compartas en todo el tenant."
      ]
    ],
    "checks": [
      "Una solicitud guardada desde la interfaz aparece en Dataverse; al volver a la app se visualiza el registro."
    ],
    "fallback": "Si Power Fx usa otra configuración regional, revisa separadores y nombres de campos. Si el editor no deja usar Dataverse, captura una evidencia y revisa la licencia.",
    "copy": [
      [
        "Fórmulas Power Fx (usar por separado)",
        "// Sustituye los nombres por tus controles reales\nNewForm(frmSolicitud)\nSubmitForm(frmSolicitud)\nResetForm(frmSolicitud)\n// La galería usa la tabla propia de Solicitudes\ngalSolicitudes.Selected"
      ]
    ],
    "legacyData": false
  },
  {
    "id": "m4-1",
    "cl": 2,
    "title": "app basada en modelos",
    "time": "35 min",
    "kind": "Práctica complementaria",
    "portal": "apps",
    "legacy": true,
    "legacyModule": "m4",
    "legacyIndex": 1,
    "nodes": [
      [
        "Dataverse",
        "Clientes · Solicitudes · Categorías"
      ],
      [
        "Canvas",
        "Captura visual"
      ],
      [
        "Model-driven",
        "Vistas, formularios y seguimiento"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Dentro de la solución, crea una aplicación basada en modelos con nombre único."
      ],
      [
        "Paso 2",
        "En el diseñador agrega páginas de las tablas Solicitudes, Clientes y Categorías."
      ],
      [
        "Paso 3",
        "Edita la vista de Solicitudes para mostrar Titulo, Estado, Cliente y Prioridad."
      ],
      [
        "Paso 4",
        "Edita el formulario principal para incluir los lookups; guarda y publica personalizaciones."
      ],
      [
        "Paso 5",
        "Publica la app, ejecútala y filtra las solicitudes Nuevas. Abre un registro y cambia su Estado."
      ],
      [
        "Paso 6",
        "Explica por qué el modelo de datos permite generar una interfaz con menos diseño manual."
      ]
    ],
    "checks": [
      "La app publicada tiene navegación entre las tres tablas; se puede crear y editar una solicitud de ejemplo."
    ],
    "fallback": "",
    "legacyData": false
  },
  {
    "id": "m5-0",
    "cl": 3,
    "title": "flujo manual con condición",
    "time": "40 min",
    "kind": "Práctica complementaria",
    "portal": "flows",
    "legacy": true,
    "legacyModule": "m5",
    "legacyIndex": 0,
    "nodes": [
      [
        "Disparador",
        "Botón manual o fila nueva"
      ],
      [
        "Condición",
        "Prioridad Alta"
      ],
      [
        "Acción",
        "Compose / actualizar estado / aviso"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Abre Power Automate y selecciona {{ENTORNO}}. Crea un flujo instantáneo con desencadenador manual; usa nombre propio."
      ],
      [
        "Paso 2",
        "Añade una entrada de texto llamada Prioridad al disparador."
      ],
      [
        "Paso 3",
        "Crea una condición: Prioridad es igual a Alta."
      ],
      [
        "Paso 4",
        "En la rama verdadera agrega Compose con el texto Revisión urgente. En la falsa agrega Compose con el texto Revisión normal."
      ],
      [
        "Paso 5",
        "Guarda y prueba dos veces, con Alta y Baja. Abre el historial de ambas ejecuciones."
      ],
      [
        "Paso 6",
        "Comprueba en las salidas de las acciones qué rama se ejecutó; documenta las capturas."
      ]
    ],
    "checks": [
      "Dos ejecuciones correctas con ramas diferentes."
    ],
    "fallback": "Compose y Condition no dependen de un buzón. Si aparecen restricciones, conserva el diseño y pide revisión de licencia.",
    "legacyData": false
  },
  {
    "id": "m5-1",
    "cl": 3,
    "title": "automatización de Dataverse",
    "time": "30 min",
    "kind": "Práctica complementaria",
    "portal": "flows",
    "legacy": true,
    "legacyModule": "m5",
    "legacyIndex": 1,
    "nodes": [
      [
        "Disparador",
        "Botón manual o fila nueva"
      ],
      [
        "Condición",
        "Prioridad Alta"
      ],
      [
        "Acción",
        "Compose / actualizar estado / aviso"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Crea un flujo de nube automatizado desde tu solución. Si la licencia y la política del entorno lo permiten, usa el disparador Dataverse When a row is added, modified or deleted."
      ],
      [
        "Paso 2",
        "Selecciona cambio Added, tabla propia Solicitudes y ámbito de organización si el conector lo permite. No selecciones tablas compartidas."
      ],
      [
        "Paso 3",
        "Agrega condición de prioridad alta y acción Compose, sin enviar correo real. Como ampliación, usa Update a row para actualizar un campo de seguimiento propio."
      ],
      [
        "Paso 4",
        "Guarda, activa el flujo y crea una solicitud desde Power Apps; examina el historial."
      ],
      [
        "Paso 5",
        "Apaga el flujo de demostración cuando finalice la práctica y conserva la evidencia."
      ]
    ],
    "checks": [
      "La creación de una fila dispara un flujo y la ejecución muestra las salidas. Si no hay licencia, el flujo manual del lab es la evidencia alternativa."
    ],
    "fallback": "Dataverse es conector premium. Power Automate Free por sí solo no concede ese derecho. Si no está disponible, muestra la arquitectura como demo del instructor.",
    "legacyData": false
  },
  {
    "id": "m6-0",
    "cl": 4,
    "title": "agente de orientación sobre solicitudes",
    "time": "50 min",
    "kind": "Práctica complementaria",
    "portal": "agents",
    "legacy": true,
    "legacyModule": "m6",
    "legacyIndex": 0,
    "nodes": [
      [
        "Pregunta",
        "Usuario solicita información"
      ],
      [
        "Agente",
        "Instrucciones + conocimiento"
      ],
      [
        "Respuesta segura",
        "Verificación y escalamiento"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Abre Copilot Studio con tu cuenta del curso y selecciona el entorno {{ENTORNO}}. Si el servicio solicita licencia de prueba, consulta al instructor antes de activarla."
      ],
      [
        "Paso 2",
        "Crea un agente con nombre único y objetivo Asistente de solicitudes ficticias. Configura instrucciones del bloque de texto."
      ],
      [
        "Paso 3",
        "Crea una fuente de conocimiento de prueba con las reglas ficticias descargables en Recursos de datos (no uses documentos reales). Si no permite cargar archivo, incorpora las reglas al prompt de demostración."
      ],
      [
        "Paso 4",
        "En el panel de prueba pregunta por el proceso para abrir una solicitud y el significado de prioridad Alta."
      ],
      [
        "Paso 5",
        "Pregunta por información de una persona que no existe en la fuente. Comprueba que no inventa una respuesta."
      ],
      [
        "Paso 6",
        "Si está disponible, añade una herramienta o flujo de agente sin operación externa real; solicita confirmación antes de cualquier acción."
      ]
    ],
    "checks": [
      "Responde dos preguntas basadas en la fuente y reconoce un caso desconocido. No publica un agente en un canal externo."
    ],
    "fallback": "Copilot Studio y capacidades generativas pueden requerir derechos y capacidad específica. Si no hay acceso, realiza la demostración desde la cuenta autorizada del instructor.",
    "copy": [
      [
        "Instrucciones del agente",
        "Eres un agente de orientación de una empresa ficticia.\nResponde solo con la política de solicitudes proporcionada.\nSi falta información, indica que no puedes confirmarla y sugiere contactar a soporte.\nNo solicites datos personales ni contraseñas.\nAntes de iniciar una acción, pide confirmación."
      ]
    ],
    "legacyData": true
  },
  {
    "id": "m6-1",
    "cl": 4,
    "title": "evaluación y publicación responsable",
    "time": "25 min",
    "kind": "Práctica complementaria",
    "portal": "agents",
    "legacy": true,
    "legacyModule": "m6",
    "legacyIndex": 1,
    "nodes": [
      [
        "Pregunta",
        "Usuario solicita información"
      ],
      [
        "Agente",
        "Instrucciones + conocimiento"
      ],
      [
        "Respuesta segura",
        "Verificación y escalamiento"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "En la prueba del agente, registra resultados de tres preguntas válidas y dos fuera de alcance."
      ],
      [
        "Paso 2",
        "Comprueba referencias, exactitud y trato de datos ficticios. Identifica una alucinación o respuesta ambigua si existe."
      ],
      [
        "Paso 3",
        "Explica los canales y el impacto de la autenticación, uso de herramientas y publicación. No publiques al público sin autorización."
      ],
      [
        "Paso 4",
        "Comenta analítica, evaluaciones, aprobación de acciones y el papel de MCP como integración de herramientas."
      ]
    ],
    "checks": [
      "Matriz de cinco preguntas con resultado esperado y resultado observado; dos mejoras propuestas para el agente."
    ],
    "fallback": "",
    "legacyData": true
  },
  {
    "id": "extra-0",
    "cl": 3,
    "title": "prototipo de portal",
    "time": "25 min",
    "kind": "Práctica complementaria",
    "portal": "pages",
    "legacy": true,
    "legacyModule": "extra",
    "legacyIndex": 0,
    "nodes": [
      [
        "Cliente externo",
        "Navegador"
      ],
      [
        "Power Pages",
        "Autenticación y roles web"
      ],
      [
        "Dataverse",
        "Permisos de tabla"
      ]
    ],
    "steps": [
      [
        "Paso 1",
        "Abre Power Pages y selecciona {{ENTORNO}} si el plan de prueba y el entorno lo permiten. No crees un sitio en un entorno de otro curso."
      ],
      [
        "Paso 2",
        "Crea un sitio de prueba con nombre propio; agrega una página Acerca de soporte."
      ],
      [
        "Paso 3",
        "Añade texto de orientación sobre solicitudes y revisa la vista previa del sitio."
      ],
      [
        "Paso 4",
        "Explica cómo los permisos de tabla y roles web protegerían formularios con datos. No concedas acceso anónimo a tablas de negocio."
      ],
      [
        "Paso 5",
        "Conserva el sitio sin publicación externa para la demo. Si no puedes crearlo, dibuja el portal y describe los permisos."
      ]
    ],
    "checks": [
      "El alumno distingue el portal público de la app interna y no expone datos. Power Pages se incluye como complemento del curso, no como dominio independiente del examen revisado."
    ],
    "fallback": "",
    "legacyData": false
  }
];
const officialDemos = [
  {
    "id": "oficial-0",
    "n": 0,
    "cl": 1,
    "title": "Validación del entorno",
    "time": "15 min sugeridos",
    "kind": "Lab oficial",
    "portal": "apps",
    "official": true,
    "steps": [
      [
        "Paso 1",
        "Inicia sesión con tu cuenta individual y selecciona el entorno del curso en lugar de Dev One."
      ],
      [
        "Paso 2",
        "Comprueba que puedes abrir Tablas y Aplicaciones de Power Apps."
      ],
      [
        "Paso 3",
        "Descarga el ZIP original y extrae Room Reservations.xlsx."
      ]
    ],
    "checks": [
      "Entorno accesible y archivo Excel original disponible."
    ],
    "fallback": "No utilizar credenciales administrativas compartidas.",
    "links": [
      [
        "Abrir guía oficial",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DL0_Validate_lab_environment.html"
      ]
    ],
    "downloads": [
      [
        "Room Reservations.zip (Microsoft)",
        "https://raw.githubusercontent.com/MicrosoftLearning/PL-900-Microsoft-Power-Platform-Fundamentals/master/Allfiles/Room%20Reservations.zip"
      ]
    ]
  },
  {
    "id": "oficial-1",
    "n": 1,
    "cl": 1,
    "title": "Modelo de datos de Dataverse",
    "time": "30 min oficiales",
    "kind": "Lab oficial",
    "portal": "apps",
    "official": true,
    "steps": [
      [
        "Paso 1",
        "En tu solución personal crea Facility Request con sufijo único; configura campos según la guía original."
      ],
      [
        "Paso 2",
        "Configura las opciones y conserva los enteros de prioridad 3 (High) y 4 (Urgent)."
      ],
      [
        "Paso 3",
        "Carga datos de prueba. Crea Room con sufijo propio mediante Copilot o la alternativa manual del lab."
      ],
      [
        "Paso 4",
        "Añade una búsqueda desde solicitudes hacia Room y comprueba la relación."
      ]
    ],
    "checks": [
      "Dos tablas propias, datos de ejemplo y lookup funcional."
    ],
    "fallback": "El laboratorio ofrece procedimiento manual si Copilot no está disponible.",
    "links": [
      [
        "Abrir guía oficial",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab1_Data_Model.html"
      ]
    ]
  },
  {
    "id": "oficial-2",
    "n": 2,
    "cl": 2,
    "title": "Aplicación canvas",
    "time": "45 min oficiales",
    "kind": "Lab oficial",
    "portal": "apps",
    "official": true,
    "steps": [
      [
        "Paso 1",
        "Importa Room Reservations.xlsx y prueba la app generada."
      ],
      [
        "Paso 2",
        "Crea la app de solicitudes sobre la tabla Dataverse que construiste en el Lab 1."
      ],
      [
        "Paso 3",
        "Personaliza bienvenida y añade una pantalla para registrar salas."
      ],
      [
        "Paso 4",
        "Configura navegación y guardado; verifica la creación de una solicitud y publica tu app."
      ]
    ],
    "checks": [
      "App de lienzo con formulario, navegación y escritura de prueba."
    ],
    "fallback": "Adapta nombres de tablas y controles a los que realmente existen.",
    "links": [
      [
        "Abrir guía oficial",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab2_Canvas_App.html"
      ]
    ],
    "downloads": [
      [
        "Room Reservations.zip (Microsoft)",
        "https://raw.githubusercontent.com/MicrosoftLearning/PL-900-Microsoft-Power-Platform-Fundamentals/master/Allfiles/Room%20Reservations.zip"
      ]
    ]
  },
  {
    "id": "oficial-3",
    "n": 3,
    "cl": 2,
    "title": "Aplicación model-driven",
    "time": "30 min oficiales",
    "kind": "Lab oficial",
    "portal": "apps",
    "official": true,
    "steps": [
      [
        "Paso 1",
        "Crea la aplicación y agrega las tablas propias de solicitudes y Room a la navegación."
      ],
      [
        "Paso 2",
        "Organiza las páginas en los grupos de la guía original."
      ],
      [
        "Paso 3",
        "Personaliza tu vista y formulario; no modifiques tablas comunes Account o Contact."
      ],
      [
        "Paso 4",
        "Publica y prueba un registro desde la aplicación."
      ]
    ],
    "checks": [
      "App publicada con navegación, vista y formulario."
    ],
    "fallback": "No edites definiciones o registros de tablas compartidas.",
    "links": [
      [
        "Abrir guía oficial",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab3_Model_driven_App.html"
      ]
    ]
  },
  {
    "id": "oficial-4",
    "n": 4,
    "cl": 3,
    "title": "Flujo automático de Power Automate",
    "time": "30 min oficiales",
    "kind": "Lab oficial",
    "portal": "flows",
    "official": true,
    "steps": [
      [
        "Paso 1",
        "Crea un flujo automatizado con el disparador de Dataverse sobre tu tabla de solicitudes."
      ],
      [
        "Paso 2",
        "Recupera la fila creada y configura una condición OR para prioridades 3 y 4."
      ],
      [
        "Paso 3",
        "Si tienes licencia y buzón autorizado, configura Outlook para enviar una notificación a un destinatario de prueba."
      ],
      [
        "Paso 4",
        "Genera una solicitud alta; revisa el historial y la notificación. Desactiva el flujo al terminar."
      ]
    ],
    "checks": [
      "Ejecución correcta y aviso recibido. Si utilizas Compose, anota que el correo oficial no se completó."
    ],
    "fallback": "Dataverse y Outlook requieren derechos específicos. Compose es una alternativa docente, no reemplaza la finalización del lab original.",
    "links": [
      [
        "Abrir guía oficial",
        "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab4_Create_flow.html"
      ]
    ]
  }
];
const legacyDatasets = {
  "Clientes": [
    [
      "CodigoCliente",
      "Nombre",
      "Correo"
    ],
    [
      "C001",
      "Empresa Demo Norte",
      "demo.norte@example.invalid"
    ],
    [
      "C002",
      "Empresa Demo Centro",
      "demo.centro@example.invalid"
    ],
    [
      "C003",
      "Empresa Demo Sur",
      "demo.sur@example.invalid"
    ]
  ],
  "Categorias": [
    [
      "CodigoCategoria",
      "Nombre"
    ],
    [
      "CAT01",
      "Soporte técnico"
    ],
    [
      "CAT02",
      "Facturación"
    ],
    [
      "CAT03",
      "Información general"
    ]
  ],
  "Solicitudes": [
    [
      "CodigoSolicitud",
      "Titulo",
      "CodigoCliente",
      "CodigoCategoria",
      "Prioridad",
      "Estado",
      "FechaSolicitud"
    ],
    [
      "S001",
      "Acceso a servicio",
      "C001",
      "CAT01",
      "Alta",
      "Nueva",
      "2026-12-01"
    ],
    [
      "S002",
      "Consulta de factura",
      "C002",
      "CAT02",
      "Media",
      "En curso",
      "2026-12-02"
    ],
    [
      "S003",
      "Información de planes",
      "C003",
      "CAT03",
      "Baja",
      "Nueva",
      "2026-12-03"
    ]
  ],
  "Politica": "POLÍTICA FICTICIA DE SOLICITUDES — LAB PL-900\nPara abrir una solicitud indique un título, categoría, prioridad y descripción breve.\nPrioridad Alta: servicio indisponible o impacto operativo significativo. Prioridad Media: inconveniente parcial. Prioridad Baja: consulta general.\nLos estados son Nueva, En curso y Cerrada. El operador revisa solicitudes y actualiza el estado.\nNo se prometen tiempos de respuesta. Para temas no cubiertos, remita a soporte. Nunca solicite credenciales."
};
const portal = {
  "apps": "https://make.powerapps.com/",
  "flows": "https://make.powerautomate.com/",
  "pages": "https://make.powerpages.microsoft.com/",
  "agents": "https://copilotstudio.microsoft.com/",
  "admin": "https://admin.powerplatform.microsoft.com/"
};
const officialBase = "https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/";
const officialRepo = "https://github.com/MicrosoftLearning/PL-900-Microsoft-Power-Platform-Fundamentals";
