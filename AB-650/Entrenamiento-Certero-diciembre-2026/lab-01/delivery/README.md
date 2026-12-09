# AB-650 · Lab 1 · Delivery E5

Entrenamiento Certero, Perú · Guía del instructor para una práctica de 40 minutos. Los resultados de esta guía son esperados para el escenario, no registros del tenant.

## Apertura · Un día como administrador del tenant

> «Contoso va a incorporar a Hana y Marco al piloto. Antes de darles acceso, vamos a revisar el tenant. Después llega un reporte de Teams y un pedido para recuperar un Excel de Finanzas. En cada caso vamos a decidir primero y verificar después».

| Bloque | Tiempo | Pregunta para el grupo |
|---|---|---|
| Configuración base | 10 min | ¿Cómo verificás que el cambio quedó guardado? |
| Licencias | 15 min | ¿Quién recibe E5 cuando solo licenciamos el grupo padre? |
| Operación y recuperación | 15 min | ¿Qué evidencia justifica escalar o restaurar? |

## Preparación

Usá el tenant de laboratorio y sus credenciales desde Lab Info. Los nueve usuarios preparados para el curso conservan sus licencias. Si el tenant preconfigurado muestra 20/20 ocupadas en Microsoft 365 E5 (no Teams) y Teams Enterprise, liberá ambos productos de Christie Cline y Debra Berger, según el guion del lab. En un tenant propio, usá puestos E5 libres o cuentas de prueba autorizadas. Prepará los reportes de SEA-DEV1 y SEA-DEV2 antes de clase: el guion estima 5–10 minutos por prueba. Usá resultados rotulados como simulados si falta un cliente.

## 1. Configuración base · 10 min

> ¿Cómo comprobás que el tenant quedó configurado y detectás la causa del fallo SPF?

### 1.1 · Perfil de la organización · 4 min

**Dónde:** Microsoft 365 admin center → Show all → Settings → Org settings → Organization profile → Organization information

1. En **Technical contact**, ingresá el correo de administración de la práctica.
2. Pulsá **Save**.
3. Volvé a abrir **Organization information** y comprobá el correo.
4. Pulsá **Edit address** para abrir **Billing accounts**.
5. Seleccioná la cuenta de facturación y ubicá **Sold to address**.

**Dirección del laboratorio.** En la cuenta **Contoso**, abrí **Sold to address → Edit** y usá los datos de la tabla. Pulsá **Save** y reabrí la dirección para verificarla. Si el guardado falla, registrá «dirección sin cambios» y continuá.

| Campo | Valor |
|---|---|
| First name | Allan |
| Last name | Deyoung |
| Address line 1 | One Microsoft Way |
| City | Redmond |
| State | Washington |
| Zip | 98052 |
| Email | Cuenta administradora del lab |

> Si usás tu propio tenant, consultá la dirección y conservá los datos de facturación reales.

**Verificación:** El correo del contacto técnico coincide con el valor que guardaste.

### 1.2 · Tema e informes · 3 min

**Dónde:** Org settings → Organization profile → Custom themes → Default theme → Colors

1. En **Navigation bar color**, ingresá `#0F6CBD`.
2. Comprobá el contraste de **4.5:1**.
3. Pulsá **Save**.
4. Abrí **Org settings → Services → Reports**.
5. Comprobá que esté marcada **Conceal user, group, and site names in all reports**.
6. Si estaba desmarcada, marcala y pulsá **Save**.

**Verificación:** Reabrí ambos paneles y comprobá el color y la opción de privacidad.

### 1.3 · Caso DNS · 3 min

**Dónde:** Caso escrito de `contoso.com`

1. Identificá el TXT de verificación `MS=ms12345678`.
2. Identificá el MX que dirige el correo entrante.
3. Explicá el efecto de `v=spf1 -all`.
4. Proponé un SPF si Exchange Online es el único emisor autorizado.

**Respuesta del caso.** El SPF `v=spf1 -all` no autoriza emisores. Si Exchange Online es el único, proponé `v=spf1 include:spf.protection.outlook.com -all`. Analizá los registros sin cambiar DNS.

**Verificación:** Explicá qué registro acredita propiedad, cuál enruta correo entrante y cuál identifica emisores autorizados.

## 2. Licencias por grupo · 15 min

> Antes de asignar E5, predecí quién lo recibirá cuando solo licenciás al grupo padre.

### 2.1 · Puestos y usuarios · 4 min

**Dónde:** Microsoft 365 admin center → Billing → Licenses

1. Comprobá que haya dos puestos E5 disponibles.
2. Abrí **Users → Active users → Add a user**.
3. Creá la primera cuenta con el dominio del laboratorio.
4. Seleccioná **Create user without product license**.
5. Completá el asistente y repetí para la segunda cuenta.

| Usuario | Username |
|---|---|
| Hana Kimura | `HanaK` |
| Marco Rossi | `MarcoR` |

**Verificación:** Ambas cuentas figuran como **Unlicensed**.

### 2.2 · Grupos de seguridad · 4 min

**Dónde:** Microsoft Entra admin center → Groups → All groups → New group

1. Creá el grupo padre con **Security** y membresía **Assigned**.
2. Agregá al primer usuario al grupo padre.
3. Creá el grupo hijo con **Security** y membresía **Assigned**.
4. Agregá al segundo usuario al grupo hijo.
5. Abrí **Members** en el padre e incorporá el grupo hijo con **Add members**.

| Grupo | Miembro directo |
|---|---|
| `LAB1-Licensing-Direct` | Hana Kimura y `LAB1-Licensing-Nested` |
| `LAB1-Licensing-Nested` | Marco Rossi |

**Verificación:** El grupo padre muestra directamente al primer usuario y al grupo hijo.

### 2.3 y 2.4 · Asignación inicial y diagnóstico · 4 min

**Dónde:** Microsoft 365 admin center → Billing → Licenses → Microsoft 365 E5 (no Teams)

1. Anotá el contador antes de asignar.
2. Pulsá **Assign licenses**.
3. Seleccioná únicamente el grupo padre.
4. Confirmá con **Assign licenses**.
5. Esperá a que se procese la asignación.
6. Abrí **Users → Active users** y compará ambos usuarios.

**Resultado esperado.** Hana recibe E5, Marco figura sin licencia y el contador pasa de 18/20 a 19/20. Si Hana sigue sin licencia, comprobá si la asignación está pendiente o hay errores en **Errors & issues**.

**Verificación:** La fila del padre muestra **Assignment type = Group**. Registrá el contador y el estado de cada cuenta.

### 2.5 · Corrección y planes · 3 min

**Dónde:** Billing → Licenses → Microsoft 365 E5 (no Teams)

1. Asigná E5 al grupo hijo con **Assign licenses**.
2. Confirmá que ambos grupos aparecen en la lista.
3. Abrí **Users → Active users** una vez procesada la asignación.
4. Seleccioná al segundo usuario.
5. Abrí **Licenses and apps → Apps**.
6. Anotá los planes visibles incluidos en E5 y cerrá sin guardar.

**Resultado esperado.** Marco recibe E5 y el contador pasa de 19/20 a 20/20. Buscá **Microsoft Entra ID P2** y registrá el nombre exacto del plan de **Defender for Office 365**. Teams Enterprise queda disponible por separado. En este entorno, la experiencia de IA disponible es Copilot Chat.

**Verificación:** El segundo usuario figura con E5. Registrá los planes observados.

| Estado | Hana | Marco | E5 asignadas en el tenant del curso |
|---|---|---|---|
| Después de liberar los puestos | Sin licencia | Sin licencia | 18/20 |
| E5 solo para Direct | E5 | Sin licencia | 19/20 |
| E5 para Direct y Nested | E5 | E5 | 20/20 |

## 3. Salud, conectividad y recuperación · 15 min

> ¿Qué evidencia justifica escalar el reporte de Teams y cómo recuperarías el Excel de Finanzas?

### 3.1 · Service Health · 4 min

**Dónde:** Microsoft 365 admin center → Health → Service health

1. Revisá el estado de los servicios en **Overview**.
2. En **Issue history**, anotá el ID, servicio y hora de un aviso o incidente reciente si aparece.
3. Abrí **Customize → Email**.
4. Activá **Send me email notifications about service health**.
5. Seleccioná la dirección principal, los tres tipos de aviso y todos los servicios.
6. Pulsá **Save**.

**Verificación:** Reabrí **Customize → Email** y comprobá las preferencias guardadas.

### 3.2 · Conectividad · 5 min en clase

**Dónde:** Health → Network connectivity → Network connectivity test

1. Prepará dos reportes antes de clase y abrí **Details** en ambos.
2. Compará las salidas a Internet y el punto de entrada de Exchange.
3. Registrá HTTPS y WSS para Copilot por separado.
4. Compará el porcentaje de pérdida UDP para Teams.
5. Anotá las URL señaladas, si aparecen.
6. Contrastá el resultado con **Service Health**.

**Antes de clase.** Ejecutá la prueba en **SEA-DEV1** y **SEA-DEV2**. El guion estima 5–10 minutos por prueba. Si falta un cliente, rotulá sus resultados como simulados.

**Interpretación.** Pérdida UDP similar y una salida compartida, sin incidente coincidente, justifican investigar esa ruta. Compará con otra red para poner a prueba la hipótesis.

**Verificación:** Escribí una hipótesis y qué prueba harías para comprobarla.

### 3.3 · Requisitos de Backup · 2 min

**Dónde:** Settings → Microsoft 365 Backup → Go to Pay-as-you-go

1. Localizá **Add a billing policy**.
2. Registrá qué permisos sobre Azure indica el portal.
3. En **Services**, ubicá **Microsoft 365 Backup → Connect a policy**.

En el tenant del lab, **Add a billing policy** aparece deshabilitado. La demostración termina en **Connect a policy**, sin abrir la configuración de cobro.

**Verificación:** La tarea termina tras identificar la política y los roles **Owner** o **Contributor** sobre la suscripción de Azure.

### 3.4 · Restauración en SharePoint · 4 min

**Dónde:** Caso escrito de un Excel de Finanzas sobrescrito

1. Comprobá si hay una versión válida en el historial.
2. Si el caso requiere Backup, elegí un punto anterior a la sobrescritura.
3. Definí qué contenido recuperar y el destino.
4. Indicá quién aprueba el punto de restauración.
5. Definí cómo comprobarías que el Excel recuperado es correcto.

**Respuesta del caso.** Si hace falta Backup, elegí **Selected content only** y **Create a new folder and restore to it**. El propietario del sitio y el responsable de Finanzas aprueban el punto. El propietario del sitio valida el contenido antes del reemplazo.

**Verificación:** Dejá documentada la decisión. El ejercicio es de planificación.

**Preguntas de salida**

1. **Marco sigue sin E5 después de licenciar el grupo padre. ¿Qué comprobás?** Su membresía directa y el estado de procesamiento. Su grupo hijo necesita su propia asignación para reproducir la solución del lab.
2. **Dos clientes pierden paquetes en la misma salida y Service Health no muestra coincidencias. ¿Qué harías?** Probar desde otra red y comparar. La ruta compartida es una hipótesis.
3. **Hay una versión válida del Excel anterior al error. ¿Por dónde empezás?** Por el historial de versiones del archivo. Si se requiere Backup, recuperá solo el contenido afectado y validalo en una carpeta nueva.

Conservá usuarios, grupos y configuración para el Lab 2.

## Referencias

- [Licencias por grupos](https://learn.microsoft.com/microsoft-365/admin/manage/manage-group-licenses)
- [Prueba de conectividad de Microsoft 365](https://learn.microsoft.com/microsoft-365/enterprise/office-365-network-mac-perf-onboarding-tool)
- [Configurar Microsoft 365 Backup](https://learn.microsoft.com/microsoft-365/backup/backup-setup)
- [Restaurar datos con Microsoft 365 Backup](https://learn.microsoft.com/microsoft-365/backup/backup-restore-data)
