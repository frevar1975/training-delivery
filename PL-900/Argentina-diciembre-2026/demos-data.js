/* Demos originales del instructor PL-900. No contiene usuarios ni credenciales reales. */
const docDemos = [
{
 id:"03-01",cl:3,title:"Entornos y preparación del tenant",slides:"70–72",time:"3 min · dentro de teoría",kind:"Microdemo",portal:"admin",
 problem:"Un creador entra a otro tenant y no encuentra sus tablas ni sus flujos.",solution:"Comprueba identidad, entorno, tipo, Dataverse y permisos antes de tocar los recursos.",analogy:"Un edificio (tenant) con laboratorios independientes (entornos).",
 nodes:[["Cuenta autorizada","Microsoft Entra"],["Centro de administración","Lista de entornos"],["Entorno seleccionado","Tipo y región"],["Dataverse","Tablas y soluciones"]],
 steps:[
 ["Abrir el centro de administración","Entra en el portal con la cuenta habilitada de {{TENANT}}. En Administrar → Entornos (o sección Entornos), verifica la organización visible. No crees ni elimines entornos."],
 ["Identificar el entorno","Abre {{ENTORNO}}. Señala el tipo, región, URL del entorno (si tiene Dataverse) y si es administrado. Compara con el entorno predeterminado solo si está visible."],
 ["Confirmar en Maker","Abre make.powerapps.com y selecciona {{ENTORNO}}. Verifica que las tablas estén disponibles. Explica por qué no se comparten recursos automáticamente entre entornos."]
 ],checks:["La cuenta y el entorno coinciden con el perfil seleccionado.","Se distingue Developer, Sandbox, Production y Default sin confundirlos con tenants."],
 fallback:"Si no tienes rol administrativo, muestra el selector de entornos del Maker Portal y utiliza la comparación conceptual; no solicites elevación para el laboratorio.",
 links:[["Centro de administración","https://admin.powerplatform.microsoft.com/"],["Tipos de entorno","https://learn.microsoft.com/power-platform/admin/environments-overview"]],
 copy:[["Validación opcional (PAC CLI ya instalado)","pac auth list\npac env list"]]
},
{
 id:"03-02",cl:3,title:"Seguridad de datos y políticas DLP",slides:"73–75",time:"4 min · dentro de teoría",kind:"Microdemo",portal:"admin",
 problem:"El área contable debe ver sus solicitudes sin poder copiar información a servicios no autorizados.",solution:"Diferencia permiso sobre registros (rol de Dataverse) y compatibilidad de conectores (política de datos).",analogy:"El llavero abre las habitaciones; la política de salida controla qué herramientas pueden transportar datos.",
 nodes:[["Usuario de prueba","Identidad"],["Rol de seguridad","Permisos sobre tablas"],["Dataverse","Datos ficticios"],["Política de datos","Grupos de conectores"]],
 steps:[
 ["Inspeccionar un rol","En {{ENTORNO}}, abre Configuración → Usuarios y permisos → Roles de seguridad (si disponible). Inspecciona un rol existente. Señala lectura, creación y escritura; no lo edites."],
 ["Mostrar una política","En el centro de administración abre Políticas de datos. Selecciona una política aplicable, si existe, y muestra grupos Empresarial, No empresarial y Bloqueado. Solo inspección."],
 ["Comparar escenarios","Un usuario sin lectura no accede a la fila aunque la política permita los conectores. Un usuario con lectura puede tener un flujo bloqueado por una política de datos. Explica que clasificar conectores en grupos distintos restringe su uso conjunto."]
 ],checks:["Se explica correctamente rol versus DLP.","No se cambió ninguna política ni permiso de la organización."],
 fallback:"Si no hay roles/políticas visibles, utiliza el diagrama: no alteres una política real, especialmente en un tenant compartido.",
 links:[["Roles de seguridad","https://learn.microsoft.com/power-platform/admin/database-security-configure"],["Políticas de datos","https://learn.microsoft.com/power-platform/admin/wp-data-loss-prevention"]]
},
{
 id:"03-03",cl:3,title:"ALM y soluciones",slides:"80–83",time:"3 min · dentro de teoría",kind:"Microdemo",portal:"apps",
 problem:"Una app, tabla y flujo se modifican directamente en producción y no se puede reproducir el cambio.",solution:"Agrupa componentes en una solución no administrada de desarrollo y explica la exportación administrada a otro entorno.",analogy:"La receta editable se prepara en cocina; el paquete sellado se entrega a otro local.",
 nodes:[["Desarrollo","Solución no administrada"],["Exportar","Paquete administrado"],["Prueba / Producción","Importar y validar"],["Control de cambios","Versiones y dependencias"]],
 steps:[
 ["Abrir soluciones","En make.powerapps.com selecciona {{ENTORNO}} y ve a Soluciones. Inspecciona una solución de práctica y sus tablas, apps y flujos."],
 ["Explicar las dos modalidades","Muestra la opción de exportación (sin ejecutarla si no hay autorización). No administrada: edición en desarrollo. Administrada: distribución a destino. No se puede asumir que todos los componentes se puedan editar directamente en destino."],
 ["Identificar dependencias","Señala conexiones, referencias de conexión y variables de entorno cuando existan. No exportes datos reales, ni importes paquetes en producción."]
 ],checks:["Se distingue entorno de solución y managed de unmanaged.","Se identifica una dependencia antes de mover un componente."],
 fallback:"Si no hay una solución preparada, abre el área Soluciones y usa la arquitectura como explicación.",
 links:[["Conceptos de soluciones","https://learn.microsoft.com/power-platform/alm/solution-concepts-alm"]]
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
  "problem": "El operador necesita registrar mercadería en una interfaz sencilla; el supervisor requiere buscar, ordenar y administrar el mismo inventario.",
  "solution": "Importar una tabla desde Excel a Dataverse, generar una Canvas App, personalizarla y crear una Model-driven App sobre la misma tabla. Verificar que ambas muestran el mismo registro.",
  "analogy": "Dos puertas de atención con una sola base de datos: una interfaz personalizada y un puesto de gestión estructurado.",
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
  "problem": "Almacén y compras necesitan detectar a tiempo el nivel mínimo de mercadería sin revisar manualmente cada registro.",
  "solution": "Una actualización de la tabla de mercadería en Dataverse inicia un flujo de nube automatizado; si StockActual es menor o igual que StockMinimo, se envía una alerta por Outlook.",
  "analogy": "Un sensor de depósito avisa al responsable de compras cuando el inventario alcanza el umbral de reposición.",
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
  "problem": "Tras identificar stock bajo, el responsable de almacén necesita solicitar una compra sin aprobarla por su cuenta.",
  "solution": "Un flujo de nube instantáneo recibe los datos de una solicitud ficticia, envía una aprobación a Outlook y espera la decisión humana. No crea un pedido, ni actualiza mercadería, ni autoriza pagos reales.",
  "analogy": "La solicitud llega a la bandeja; el supervisor decide, no el sistema.",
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
  "problem": "El supervisor necesita revisar el inventario cada mañana sin abrir manualmente la aplicación de mercadería.",
  "solution": "Un flujo programado recupera hasta 20 registros de la misma tabla Dataverse, genera una tabla HTML y envía un correo al buzón de prueba.",
  "analogy": "Un despertador que prepara y entrega un informe a una hora establecida.",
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
 id:"03-LAB",cl:3,title:"Laboratorio individual: cinco procesos empresariales",slides:"96–115",time:"35 min · 19:25–20:00 BO",kind:"Lab individual",portal:"flows",
 problem:"Cada sector tiene reglas diferentes, pero repetir cinco flujos desde cero consume la clase.",solution:"Mismo patrón de disparador → condición → acción → prueba. Selecciona un perfil y modifica dos valores.",analogy:"La misma máquina, cinco recetas distintas.",
 nodes:[["Alumno","Elegir perfil"],["Tabla privada","Dos pruebas nuevas"],["Condición","Regla del área"],["Historial","Evidencia positiva y negativa"]],
 prep:true,variants:[
 ["Contabilidad · Facturas","ImporteARS ≥ 50000","75000 / 15000","Revisión de facturas"],
 ["Agro · Insumos","ImporteARS ≥ 50000","90000 / 25000","Compra de insumos"],
 ["Logística · Stock","StockActual menor o igual que StockMinimo (ambos enteros dinámicos)","3/5 y 10/5","Alerta de reposición"],
 ["Administración · Escalación","Prioridad igual a Alta (texto)","Alta / Normal","Solicitud urgente"],
 ["Contabilidad · Rendiciones","ImporteARS ≥ 50000","55000 / 15000","Revisión de rendiciones"]
 ],
 steps:[
 ["0–7 min · Preparar","Verifica tu cuenta, selecciona {{ENTORNO}} y tu tabla propia precreada con sufijo. Elige una variante. Si la tabla es compartida, usa propietario usuario/equipo, ámbito Usuario y pruebas propias; no copies conectores de otros."],
 ["7–16 min · Crear","Crea un flujo automatizado Dataverse → agregado con ámbito Usuario. Añade una condición según tu variante y un Componer en la rama verdadera (correo opcional al buzón propio)."],
 ["16–28 min · Probar","Guarda, activa y crea dos filas nuevas con los valores de la variante. Comprueba ambas ejecuciones y documenta la regla y la evidencia de rama verdadera y falsa."],
 ["28–35 min · Explicar","Muestra capturas del trigger y ambas ramas, explica qué pasaría si cambias el tipo a Modificado y qué rol o política podría bloquear el flujo."]
 ],checks:["Existe una ejecución válida de cada rama.","El alumno explica qué cambia entre su proceso y el de otro sector.","El flujo de demostración no contiene correos ni registros reales."],
 fallback:"Si falta preconfiguración o licencia, realiza la variante con un flujo instantáneo manual: entradas número/texto → condición → Componer; no afirmar que es un disparador Dataverse. Si solo se permite observar, explica y registra ambas decisiones con el simulador lógico.",
 links:[["Lab oficial 4 (referencia)","https://microsoftlearning.github.io/PL-900-Microsoft-Power-Platform-Fundamentals/Instructions/Labs/LAB%5BPL-900%5DLab4_Create_flow.html"]]
},
{
 id:"04-01",cl:4,title:"Agente empresarial con conocimiento RAG",slides:"116–122, 129–130",time:"20 min · 18:40–19:00 BO",kind:"Demo principal",portal:"agents",
 problem:"Los empleados preguntan cómo autorizar compras y rendir gastos; el equipo responde manualmente y puede inventar requisitos.",solution:"Un agente consulta una política ficticia, responde con evidencia y reconoce preguntas fuera de alcance.",analogy:"Un bibliotecario busca primero el manual antes de responder.",
 nodes:[["Usuario","Pregunta"],["Copilot Studio","Orquestación"],["Conocimiento","Política ficticia"],["Respuesta","Fundamentada o no disponible"]],
 steps:[
 ["Crear agente","En copilotstudio.microsoft.com, selecciona {{ENTORNO}}. Si hay licencia/capacidad autorizada, crea un agente desde la descripción o blanco. Nombre: PL900-Asistente-<sufijo>. Usa las instrucciones copiables."],
 ["Agregar conocimiento","En Conocimiento o Build → Knowledge, agrega el archivo Politica_Operativa_PL900.txt si el tipo está admitido. Alternativa: guarda el texto en Word .docx y súbelo o usa biblioteca SharePoint de prueba autorizada. Espera estado Listo/Ready (prepara antes)."],
 ["Configurar límites","Indica que use la política proporcionada y diga cuando no encuentre evidencia. Deshabilita web/conocimiento general si la experiencia permite ese ajuste; si no, prueba los límites mediante instrucciones. No uses documentos reales ni habilites canales externos."],
 ["Probar tres preguntas","En el chat de prueba pregunta monto, logística y tema fuera de alcance (ver datos de prueba). Verifica que las respuestas coincidan con política, que reconozca ausencia de información y muestre referencia/fuente si la experiencia la ofrece."],
 ["Explicar RAG y evaluación","Recuperación → contexto → generación. No equivale a entrenamiento del modelo ni garantiza ausencia de error. Registra cada pregunta y respuesta esperada. No publicar: usar solo chat de prueba."]
 ],checks:["El límite 50000 ARS se obtiene de la política, no de memoria.","Responde qué hacer ante mercadería dañada.","No inventa pasos para el tema no documentado; si falla, corrige instrucciones y vuelve a probar."],
 fallback:"Si la carga aún procesa, licencia/política no permite crear, muestra el agente previamente preparado o una demostración guiada de recuperación manual. No contrates capacidad ni publiques automáticamente.",
 links:[["Agregar conocimiento","https://learn.microsoft.com/microsoft-copilot-studio/knowledge-add-existing-copilot"],["Archivos de conocimiento","https://learn.microsoft.com/microsoft-copilot-studio/nlu-documents"]],
 copy:[["Instrucciones del agente","Eres un asistente de gestión empresarial ficticia. Responde en español utilizando únicamente la política de práctica disponible. Menciona la fuente cuando sea posible. No inventes importes, autorizaciones, plazos ni procedimientos. Si la política no cubre la pregunta, indica que no dispones de información verificada y remite al responsable. Nunca solicites contraseñas ni datos personales. No apruebes solicitudes."],["Preguntas de prueba","¿Desde qué importe requiere revisión una solicitud?\n¿Qué hago si llega mercadería dañada?\n¿Cuál es el plazo de pago de una factura internacional?"]]
},
{
 id:"04-02",cl:4,title:"Agente con herramienta de flujo",slides:"123, 126",time:"12 min · respaldo preconfigurado",kind:"Demo opcional",portal:"agents",
 problem:"El agente puede contestar con conocimiento, pero no ejecutar una regla determinista cuando un usuario necesita clasificar una compra.",solution:"Un flujo del agente recibe un importe numérico y devuelve un resultado sin modificar datos. Distingue conocimiento de herramienta.",analogy:"El bibliotecario consulta el manual; una calculadora aplica la regla exacta.",
 nodes:[["Usuario","¿Revisión para 75000?"],["Copilot Studio","Selecciona herramienta"],["Flujo del agente","Entrada importe → condición"],["Respuesta al agente","Revisión requerida / normal"]],
 steps:[
 ["Agregar herramienta","En tu agente de prueba en {{ENTORNO}} ve a Herramientas → Añadir herramienta → Flujo del agente (o Workflow en la experiencia nueva). Comprueba permisos y licencia. Se añade el trigger Cuando un agente llama al flujo y la acción Responder al agente."],
 ["Configurar entrada y resultado","Añade entrada de tipo Número llamada importeARS. Agrega acción Inicializar variable texto resultado. Condición: importeARS mayor o igual a 50000; si sí, Establecer variable resultado = Revisión requerida; si no, resultado = Proceso normal."],
 ["Responder y publicar el flujo","En Responder al agente agrega salida de texto resultado con la variable. Verifica respuesta síncrona (respuesta asíncrona desactivada si aparece). Guarda y publica solo el flujo de práctica, no el agente ni canales. Agrega la herramienta al agente y describe su uso para clasificar un importe ficticio."],
 ["Probar","Preguntas: ¿Una compra de 75000 requiere revisión? ¿Y una de 15000? Confirma que se invoca la herramienta en el chat de prueba y que el resultado coincide. No se crea ni aprueba ningún registro."]
 ],checks:["75000 devuelve Revisión requerida; 15000 devuelve Proceso normal.","Se distingue respuesta fundamentada por documento de resultado determinista de una herramienta.","Solo se invoca una operación sin efectos secundarios."],
 fallback:"Si el flujo de agente no está habilitado, proyecta el flujo equivalente instantáneo de Power Automate y la arquitectura conceptual. No asegures que está conectado al agente.",
 links:[["Crear flujo como herramienta","https://learn.microsoft.com/power-virtual-agents/advanced-flow-create"],["Agregar flujo al agente","https://learn.microsoft.com/power-virtual-agents/flow-agent"]],
 copy:[["Descripción de herramienta","Clasifica el importe ficticio de una compra según la política de revisión: a partir de 50000 ARS requiere revisión. Devuelve solo el resultado; no autoriza pagos ni cambia registros."]]
},
{
 id:"04-LAB",cl:4,title:"Laboratorio individual: agentes por sector",slides:"116–132",time:"50 min · 19:00–19:50 BO",kind:"Lab individual",portal:"agents",
 problem:"Cada área responde preguntas repetidas y necesita un asistente que no invente información.",solution:"Construye un agente propio con conocimiento ficticio y somételo a pruebas positivas y fuera de alcance.",analogy:"Un nuevo empleado bien entrenado en un manual y con capacidad de preguntar cuando no sabe.",
 nodes:[["Alumno","Elegir área"],["Agente","Instrucciones"],["Política ficticia","Fuente de conocimiento"],["Evaluación","3 preguntas con evidencia"]],
 variants:[
 ["Contabilidad · Facturas","¿Qué documentos exige una factura?","Código, proveedor, importe y comprobante","¿Cómo se declara el IVA?"],
 ["Agro · Compras","¿Cuándo se revisa la compra de insumos?","A partir de 50000 ARS","¿Cuál es el precio del trigo hoy?"],
 ["Logística · Stock","¿Cuándo debo alertar por stock?","Stock actual ≤ mínimo","¿Qué camión llegará hoy?"],
 ["Administración · Solicitudes","¿Cuándo debo escalar una solicitud?","Prioridad Alta por impacto operativo","¿Quién está de vacaciones?"],
 ["Contabilidad · Rendiciones","¿Qué presento para rendir gastos?","Motivo, importe y comprobante","¿Qué retención fiscal aplica?"]
 ],
 steps:[
 ["0–10 min · Diseñar","Elige un perfil, define propósito y nombre único PL900-Agente-<sufijo>. Confirma cuenta, licencia y {{ENTORNO}}."],
 ["10–20 min · Conocimiento","Crea agente, agrega política ficticia con estado listo. Si no hay archivo admitido, usa .docx de práctica o SharePoint autorizado. Copia instrucciones de la demo 04-01 y adapta el área."],
 ["20–35 min · Evaluar","Prueba la pregunta de tu sector y la pregunta fuera de alcance. Agrega una tercera pregunta reformulada o una que fuerce inventar un plazo. Compara contra el texto."],
 ["35–45 min · Refinar","Si el agente inventa, ajusta instrucciones y vuelve a probar. Si hay acceso a evaluación, registra las preguntas y resultados; si no, usa una tabla de evaluación manual."],
 ["45–50 min · Entregar","Comparte 3 resultados de prueba, fuente usada y límites. No publiques a Teams ni a sitios externos. Explica cuándo necesitarías herramienta o aprobación humana."]
 ],checks:["Dos respuestas verificables y una negativa/derivación evaluadas.","El agente no recoge información sensible ni toma decisiones de pago.","El alumno explica diferencias entre conocimiento, herramienta y flujo."],
 fallback:"Si no es posible crear agentes, trabaja por parejas con el agente docente y un registro de pruebas manual. No excedas licencia/capacidad.",
 links:[["Evaluar agentes","https://learn.microsoft.com/microsoft-copilot-studio/analytics-overview"]]
}
];
