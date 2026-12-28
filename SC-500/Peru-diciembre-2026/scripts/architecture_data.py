"""Arquitecturas docentes originales; las conexiones describen el escenario, no un inventario real."""
# Nodes: (id, column, row, icon, title, two detail lines).
# Edges: (source, target, kind, label). Only adjacent nodes are linked.
# Colors: data=blue, control=purple dashed, evidence=teal dashed, optional=gray dashed, blocked=red.
D = {}
def add(id, title, env, scope, nodes, edges, outcome, explanation, groups=()):
    D[id] = dict(title=title, env=env, scope=scope, nodes=nodes, edges=edges, outcome=outcome, explanation=explanation, groups=groups)
add("00","Preparación del beneficio MCT","mct","Directorio MCT · Microsoft 365 / Entra",
[
("file",0,0,"file","Archivo privado","profiles.json local","Sin tokens ni contraseñas"),
("ps",0,1,"terminal","PowerShell 7","Test-MCTTenant.ps1","ContextScope Process"),
("graph",1,1,"api","Microsoft Graph","Sesión delegada","Tenant / cuenta verificados"),
("sku",2,1,"list","Licencias y planes","E5 / Copilot / P2","Asignaciones individuales"),
("portal",3,1,"dashboard","Portales M365","Purview · XDR · Copilot","Disponibilidad por portal"),
("admin",1,0,"identity","Entra ID","Cuenta admin autorizada","Consentimiento de lectura"),
("test",2,0,"person","Usuarios de prueba","Principal y comparación","Licencias existentes"),
("status",3,2,"check","Evidencia de preparación","OK / pendiente por servicio","Vigencia del beneficio"),
],
[("file","ps","control","perfil"),("ps","graph","data","lectura"),("admin","graph","control","token"),("graph","sku","data","consulta"),("test","sku","control","asignación"),("sku","portal","optional","validar"),("portal","status","evidence","estado")],
"Solo lectura: ningún recurso ni licencia se crea.",
"Azure conserva su suscripción independiente; el tenant antiguo no se modifica.")
add("01","Azure RBAC y mínimo privilegio","azure","Suscripción autorizada · grupo de recursos de práctica",
[
("admin",0,0,"person","Instructor","CLI / portal","Sesión administrativa"),
("user",0,1,"person","Desarrollador","Otra sesión CLI","Usuario sin herencia de escritura"),
("entra",1,0,"identity","Microsoft Entra ID","Directorio de Azure","Identidad del usuario"),
("arm",1,1,"cloud","Azure Resource Manager","API de control","Lectura / cambio de etiqueta"),
("rbac",2,1,"shield","Azure RBAC / IAM","Alcance: grupo de recursos","Reader → Contributor"),
("rg",3,1,"folder","Resource group","Etiqueta SC500Demo","Objeto de práctica"),
("before",2,2,"lock","Reader","GET permitido","PUT → AuthorizationFailed"),
("after",3,2,"check","Contributor","Lectura y escritura","Sin administrar accesos"),
],
[("admin","entra","control","login"),("entra","arm","control","token"),("user","arm","data","ARM"),("arm","rbac","data","evalúa"),("rbac","rg","data","alcance"),("rbac","before","evidence","prueba 1"),("rg","after","evidence","prueba 2")],
"Reader no escribe; Contributor modifica la etiqueta.",
"Comprueba otros roles efectivos; un permiso heredado puede cambiar el resultado.")
add("02","Identidad administrada para una aplicación","azure","Suscripción autorizada · App Service y Key Vault",
[
("client",0,1,"terminal","Instructor / navegador","Solicita endpoint HTTPS","Solo estado JSON"),
("app",1,1,"app","Azure App Service","Web App Linux B1","Código sin credenciales"),
("mi",1,0,"identity","Identidad administrada","System-assigned","Principal de la Web App"),
("entra",2,0,"identity","Microsoft Entra ID","Emite token para Vault","Sin client secret"),
("vault",2,1,"key","Azure Key Vault","Endpoint de secretos","RBAC de plano de datos"),
("secret",3,1,"file","demo-secret","Valor sintético","No mostrar contenido"),
("role",2,2,"shield","Key Vault Secrets User","Rol de datos en el vault","Conceder / retirar"),
("result",3,2,"check","Respuesta de la app","403 → 200 → 403","Verificar propagación"),
],
[("client","app","data","HTTPS"),("app","mi","control","identidad"),("mi","entra","control","token"),("entra","vault","control","audiencia"),("app","vault","data","GET secreto"),("vault","secret","data","lectura"),("role","vault","control","RBAC"),("secret","result","evidence","estado")],
"Una aplicación obtiene acceso con identidad; nunca guarda la clave.",
"El rol se asigna a la identidad de la Web App, no al usuario ni al tenant MCT.")
add("03","Conditional Access: probar antes de aplicar","mct","Directorio MCT · Microsoft Entra ID / Office 365",
[
("admin",0,0,"person","Instructor","Portal Entra","Admin excluido"),
("user",0,1,"person","Usuario de prueba","Inicio InPrivate","Usuario control: fuera de alcance"),
("policy",2,0,"shield","SC500-PE-MFA","Report-only · Require MFA","Solo usuario principal"),
("entra",1,1,"identity","Microsoft Entra ID","Inicio de sesión","Evalúa señales del usuario"),
("ca",2,1,"shield","Conditional Access","Evalúa la política de demo","No exige MFA en Report-only"),
("m365",3,1,"app","Office 365","Recurso objetivo","Otras políticas siguen vigentes"),
("whatif",2,2,"dashboard","What If","Simulación de alcance","Usuario / recurso / contexto"),
("logs",3,2,"log","Sign-in logs","Resultado Report-only","Comparar ambos usuarios"),
],
[("user","entra","data","login"),("entra","ca","control","señales"),("policy","ca","control","alcance"),("ca","m365","data","acceso¹"),("ca","whatif","evidence","simula"),("m365","logs","evidence","evento"),("admin","policy","control","",)],
"Report-only permite observar el impacto sin imponer la política nueva.",
"¹ Otras políticas y MFA existente pueden interrumpir el inicio; no activar On en esta práctica.")
# Drop the nonadjacent admin -> policy edge; use a dedicated configuration node.
D["03"]["edges"].pop()
D["03"]["nodes"].append(("config",1,0,"list","Configuración de política","Objetivo Office 365","Exclusiones y alcance"))
D["03"]["edges"].extend([("admin","config","control","configura"),("config","policy","control","define")])
add("04","App Registration y JWT","mct","Directorio MCT · registro de aplicación single-tenant",
[
("user",0,0,"person","Usuario de prueba","Inicio de sesión","Device code si CA permite"),
("python",0,1,"terminal","Python + MSAL","Public client local","Sin contraseña ni secreto"),
("appreg",1,0,"app","App registration","sc500-demo04-jwt","Client ID · single tenant"),
("entra",1,1,"identity","Microsoft Entra ID","OAuth 2.0 / OIDC","Consentimiento User.Read"),
("token",2,1,"key","Tokens","ID token: identidad","Access token: audiencia API"),
("graph",3,1,"api","Microsoft Graph","API autorizada User.Read","Solo si se prueba llamada"),
("claims",2,2,"file","Claims seleccionados","iss · aud · exp","No imprimir tokens"),
("check",3,2,"shield","Validación de API","Firma / emisor / audiencia","Decodificar ≠ validar"),
],
[("user","python","control","inicio"),("python","entra","data","auth"),("appreg","entra","control","registro"),("entra","token","data","emite"),("token","graph","optional","access"),("token","claims","evidence","inspección"),("graph","check","control","valida")],
"ID token identifica al usuario; el access token autoriza una API.",
"La prueba local inspecciona claims; no equivale a verificar criptográficamente un JWT.")
add("05","Key Vault: separar control de datos","azure","Suscripción autorizada · grupo y bóveda de práctica",
[
("admin",0,1,"person","Instructor","Azure CLI / portal","Cuenta del directorio Azure"),
("entra",1,0,"identity","Microsoft Entra ID","Identidad y tokens","RBAC de Azure"),
("arm",1,1,"cloud","Azure Resource Manager","Plano de control","Crear / configurar vault"),
("vault",2,1,"key","Azure Key Vault","RBAC habilitado","Endpoint de datos"),
("secret",3,1,"file","demo-secret","Valor ficticio","Versión y URI"),
("role",2,0,"shield","Secrets Officer","Plano de datos","Scope limitado al vault"),
("network",2,2,"network","Networking","Red autorizada","Firewall ≠ RBAC"),
("verify",3,2,"check","Metadata de evidencia","Enabled · versión · ID","Nunca mostrar el valor"),
],
[("admin","arm","data","crear"),("entra","arm","control","token ARM"),("arm","vault","control","gestiona"),("role","vault","control","set/get"),("network","vault","control","red"),("vault","secret","data","set/get"),("secret","verify","evidence","consulta")],
"Crear una bóveda no concede permiso para escribir secretos.",
"Distingue ForbiddenByRbac de ForbiddenByFirewall; Defender solo se inspecciona.")
add("06","Key Vault: de 403 a 200 sin secretos","azure","Suscripción autorizada · misma topología de Demo 02",
[
("client",0,1,"terminal","Probe HTTPS","Prueba del endpoint","Sin imprimir el secreto"),
("mi",1,0,"identity","Managed identity","System-assigned","PrincipalId de la app"),
("app",1,1,"app","App Service","Obtiene token Entra","Python / SDK Azure"),
("role",2,0,"shield","Key Vault Secrets User","Rol de datos directo","Grant / Revoke"),
("vault",2,1,"key","Key Vault","Autorización RBAC","demo-secret"),
("status",3,1,"dashboard","Respuesta HTTP","403 si falta autorización","200 cuando autoriza"),
("denied",2,2,"lock","Antes / al retirar","Sin permiso de datos","403 esperado"),
("granted",3,2,"check","Después de Grant","Permiso en la bóveda","200 esperado"),
],
[("client","app","data","HTTPS"),("mi","app","control","token"),("app","vault","data","GET"),("role","vault","control","RBAC"),("vault","status","evidence","resultado"),("vault","denied","evidence","sin rol"),("status","granted","evidence","con rol")],
"Compara 403 → 200 → 403; la aplicación permanece intacta.",
"No confundir 500 con denegación; esperar propagación y verificar roles heredados.")
add("07","Key Vault: recuperación y protección de borrado","azure","Suscripción autorizada · ciclo de vida del secreto",
[
("admin",0,1,"person","Instructor","CLI / portal","Secrets Officer en vault"),
("role",1,0,"shield","RBAC de datos","Secrets Officer","Scope: Key Vault de demo"),
("retention",2,0,"lock","Soft delete","Retención configurada","Objeto recuperable"),
("purge",3,0,"lock","Purge Protection","Impide purga prematura","Irreversible al habilitar"),
("active",1,1,"key","Secreto activo","demo-secret","Versión sintética"),
("deleted",2,1,"file","Secreto eliminado","Soft-deleted","No disponible para GET normal"),
("recovered",3,1,"key","Secreto recuperado","Recover","Activa metadata nuevamente"),
("verify",3,2,"check","Evidencia","Estado activo / retención","No exponer valor"),
],
[("admin","active","data","crear"),("role","active","control","set"),("active","deleted","data","Delete"),("retention","deleted","control","retiene"),("deleted","recovered","data","Recover"),("purge","recovered","control","protege¹"),("recovered","verify","evidence","metadata")],
"La eliminación lógica conserva la posibilidad de recuperación.",
"¹ Purge Protection protege objetos eliminados durante retención; no es requisito de Recover.")
# Purge protection applies to deleted items, not recovered; connect to retention instead.
D["07"]["edges"][5]=("purge","retention","control","sin purga")
add("08","Azure Policy: Audit frente a Deny","azure","Suscripción autorizada · asignaciones en RG de práctica",
[
("client",0,1,"terminal","Solicitud Azure CLI","Crear NSG de demo","Sin etiqueta CentroCosto"),
("arm",1,1,"cloud","Azure Resource Manager","Solicitud de creación","Valida antes de provisionar"),
("definition",2,0,"file","Definición custom","Indexed · tag exists false","Efecto Audit / Deny"),
("policy",2,1,"shield","Azure Policy","Asignación solo RG","Audit / Deny"),
("allowed",3,1,"network","NSG creado","Audit: permite","Deny: solo con CentroCosto"),
("report",3,2,"dashboard","Compliance","Audit: no conforme","Con etiqueta: permitido"),
("rejected",2,2,"lock","Deny sin etiqueta","RequestDisallowedByPolicy","No se crea recurso"),
],
[("client","arm","data","PUT"),("arm","policy","data","evalúa"),("definition","policy","control","regla"),("policy","allowed","data","permite"),("policy","rejected","blocked","Deny"),("allowed","report","evidence","estado")],
"Audit registra incumplimiento; Deny impide una creación no conforme.",
"Repite con CentroCosto=Finanzas; los permisos RBAC son una capa diferente.")
add("09","Resource Locks: proteger el plano de control","azure","Suscripción autorizada · NSG descartable",
[
("client",0,1,"terminal","Azure CLI / portal","Editar etiqueta o borrar","Permiso ARM autorizado"),
("arm",1,1,"cloud","Azure Resource Manager","Plano de administración","Operación PATCH / DELETE"),
("delete",1,0,"lock","CanNotDelete","Permite cambios","Bloquea DELETE"),
("read",2,0,"lock","ReadOnly","Bloquea escritura","También DELETE"),
("locks",2,1,"shield","Resource Locks","Aplicados al NSG","Prevalece restricción mayor"),
("nsg",3,1,"network","NSG de práctica","CentroCosto / Fase","No tocar red productiva"),
("error",2,2,"lock","ScopeLocked","Delete o update rechazado","Según lock aplicado"),
("ok",3,2,"check","Restauración","Retirar ReadOnly propio","Edición vuelve a funcionar"),
],
[("client","arm","data","solicita"),("delete","arm","control","Delete"),("arm","locks","data","evalúa"),("read","locks","control","lectura"),("locks","nsg","data","si permite"),("locks","error","blocked","bloquea"),("nsg","ok","evidence","valida")],
"CanNotDelete protege contra borrado; ReadOnly impide cambios de control.",
"Los locks no sustituyen permisos de datos. Retira solo los locks creados por la demo.")
add("10","Azure Storage: acceso, red y protección","azure","Suscripción autorizada · Storage, red y Log Analytics",
[
("ip",0,1,"terminal","Cliente autorizado","IP exacta temporal","SAS de lectura"),
("subnet",1,0,"network","Subred autorizada","Service endpoint Storage","Regla VNet"),
("firewall",1,1,"shield","Storage firewall","Selected networks","IP y subred autorizadas"),
("sas",2,0,"key","SAS temporal","Read · stored access policy","Revocable"),
("storage",2,1,"database","Azure Blob Storage","Contenedor training-data","Sin acceso público anónimo"),
("defender",3,0,"shield","Defender for Storage","Plan / malware scanning","Solo si autorizado"),
("law",3,1,"log","Log Analytics","StorageBlobLogs","Read / Write / Delete"),
("result",2,2,"check","Prueba de acceso","200 con IP + SAS","403 al retirar IP"),
],
[("ip","firewall","data","HTTPS"),("subnet","firewall","control","regla"),("firewall","storage","data","red OK"),("sas","storage","control","permiso"),("storage","law","evidence","logs"),("defender","law","optional","señales¹"),("storage","result","evidence","estado")],
"SAS válido no evita el firewall: las dos comprobaciones son necesarias.",
"¹ Defender se inspecciona por separado; señales y funciones dependen del plan, no se garantizan.")
# Defender alerts aren't necessarily sent to LAW; depict Defender coverage relation to Storage instead.
D["10"]["edges"][5]=("defender","sas","optional","") if False else ("defender","law","optional","")
D["10"]["edges"].pop(5)
add("11","Azure SQL: Entra, auditoría y Private Link","azure","Suscripción autorizada · SQL logical server, VNet y auditoría",
[
("client",0,1,"terminal","Cliente SQL","Query editor: IP temporal","Después: cliente en VNet"),
("entra",2,0,"identity","Microsoft Entra ID","Grupo admin del servidor","Token de directorio Azure"),
("dns",1,0,"network","Private DNS zone","privatelink.database",".windows.net · vínculo VNet"),
("pe",1,1,"network","Private Endpoint","NIC privada en subred","SQL Server · Approved"),
("sql",2,1,"database","Azure SQL Database","ai-workload-db","Servidor lógico / Entra"),
("law",3,1,"log","Log Analytics","SQLSecurityAuditEvents","Auditing habilitado antes"),
("public",2,2,"lock","Acceso público","Cerrar después de PE","IP temporal retirada"),
("kql",3,2,"dashboard","Consultas KQL","Validar evento de SQL","Columnas reales del esquema"),
],
[("client","pe","data","SQL privado"),("dns","pe","control","resuelve"),("pe","sql","data","Private Link"),("entra","sql","control","token"),("sql","law","evidence","auditoría"),("public","sql","control","red"),("law","kql","evidence","KQL")],
"Primero genera auditoría por ruta autorizada; después cierra acceso público.",
"Ruta privada requiere cliente en la VNet y DNS correcto; el Query editor público puede fallar.")
add("12","Hub-spoke, segmentación y Private Link","azure","Suscripción autorizada · redes virtuales emparejadas",
[
("client",0,1,"terminal","Instructor","Portal / Azure CLI","No RDP desde Internet"),
("hub",1,1,"network","Hub VNet","Peering bidireccional","Sin firewall desplegado"),
("nsg",2,0,"shield","NSG + ASG","Subred workload","RDP denegado · HTTPS permitido"),
("vm",2,1,"vm","VM privada","NIC sin IP pública","ASG asignado"),
("dns",3,0,"network","Private DNS","privatelink.blob",".core.windows.net"),
("storage",3,2,"database","Blob Storage","Public access Disabled","Private Link aprobado"),
("pe",2,2,"network","Private Endpoint","Subred en Spoke","IP privada"),
("watch",1,2,"dashboard","Network Watcher","IP flow verify","3389 Deny / 443 Allow"),
("firewall",1,0,"shield","Firewall / UDR","Solo explicación teórica","No desplegado por script"),
],
[("client","hub","optional","topología"),("hub","vm","data","peering"),("nsg","vm","control","reglas"),("vm","pe","data","HTTPS"),("pe","storage","data","Private Link"),("watch","pe","optional",""),("firewall","hub","optional","conceptual"),("dns","storage","control","DNS¹")],
"Segmentación NSG/ASG + Private Endpoint; sin exponer la VM.",
"¹ DNS privado enlazado al Spoke; valida IP flow verify sobre la VM. Firewall/UDR es conceptual.",
[("Hub VNet",1,0,1,1),("Spoke VNet",2,0,2,2)])
# IP flow verify is against VM, not private endpoint. DNS resolution supports private endpoint, not direct storage.
D["12"]["edges"].pop(5); D["12"]["edges"].pop(-1)
D["12"]["edges"].append(("watch","hub","evidence","valida red"))
add("13","Purview DSPM para IA: exposición de datos","mct","Directorio MCT · Microsoft 365 / datos sintéticos",
[
("owner",0,0,"person","Usuario Finanzas","Acceso legítimo","Documento ficticio"),
("test",0,1,"person","Usuario comparación","Permiso Read excesivo","Solo grupo de práctica"),
("perms",1,0,"shield","SharePoint ACL","Grupo de Finanzas","Grupo extra de lectura"),
("sp",1,1,"file","SharePoint Online","Biblioteca de práctica","Datos ficticios sin etiqueta"),
("copilot",2,1,"agent","Microsoft 365 Copilot","Respeta acceso efectivo","Consulta benigna"),
("purview",3,1,"shield","Microsoft Purview","DSPM para IA","Riesgos / actividad disponible"),
("remed",3,2,"check","Remediación","Retirar permiso excesivo","Etiquetar / reevaluar"),
("dlp",2,2,"shield","Information Protection","Etiquetas / DLP","Según configuración y licencia"),
],
[("owner","perms","control","acceso"),("test","sp","data","lectura"),("perms","sp","control","ACL"),("sp","copilot","data","contenido"),("copilot","purview","evidence","actividad"),("purview","remed","evidence","hallazgo"),("dlp","copilot","control","control")],
"Copilot no amplía permisos: el oversharing previo se vuelve visible.",
"Señales DSPM y auditoría pueden tardar; verifica licencias y portales, no inventes hallazgos.")
add("14","PIM: acceso privilegiado Just-in-Time","mct","Directorio MCT · roles de Microsoft Entra (no Azure RBAC)",
[
("admin",0,0,"person","Instructor","PIM administrador","Asignación exacta de prueba"),
("test",0,1,"person","Usuario de prueba","Sin roles permanentes","Revisar grupos y herencia"),
("eligible",1,0,"identity","Asignación Eligible","Rol de directorio","No activa privilegios"),
("pim",1,1,"shield","PIM · My roles","Solicita activación","Activación Just-in-Time"),
("settings",2,0,"shield","Settings de activación","MFA / justificación","Aprobación si configurada"),
("active",2,1,"identity","Rol activo temporal","Hora inicial y final","Derechos del rol"),
("expire",3,1,"lock","Fin de acceso","Expira / Deactivate","Sin rol activo residual"),
("audit",3,2,"log","Audit history","Usuario · rol · motivo","Validar baja de asignación"),
],
[("admin","eligible","control","asigna"),("test","pim","data","solicita"),("eligible","pim","control","elegible"),("pim","active","data","activa"),("settings","active","control","requisitos"),("active","expire","data","fin"),("expire","audit","evidence","historial")],
"Eligible no es Active; el privilegio es temporal e investigable.",
"En la demo se comprueban roles directos y heredados; no activar si hay privilegios previos.")
add("15","AI Gateway y seguridad de modelos Foundry","azure","Suscripción autorizada · APIM y Foundry preaprovisionados",
[
("client",0,1,"app","Cliente de IA","Solicitud al gateway","Llave APIM de prueba"),
("auth",1,0,"shield","Políticas APIM","Subscription required","Límite de tokens LLM"),
("apim",1,1,"api","API Management","AI Gateway","Aplica inbound policies"),
("foundry",2,1,"agent","Microsoft Foundry","Endpoint del modelo","Deployment autorizado"),
("guard",2,0,"shield","Guardrails / Content filters","Prompt Shields","Filtro en deployment"),
("response",3,1,"check","Resultado de inferencia","Respuesta benigna","No divulgar contenido"),
("errors",1,2,"lock","Pruebas de control","401/403 sin llave","429 al superar límite"),
("defender",2,2,"dashboard","Defender for Cloud","Plan AI Services","Cobertura / alertas"),
],
[("client","apim","data","HTTPS"),("auth","apim","control","inbound"),("apim","foundry","data","backend"),("guard","foundry","control","filtro"),("foundry","response","data","respuesta"),("apim","errors","evidence","prueba"),("foundry","defender","optional","cobertura")],
"APIM controla consumo y autenticación; Foundry controla contenido.",
"El gateway y modelo requieren Azure; licencia Copilot MCT no aporta cuota de inferencia.")
add("16","Defender for Cloud: seguridad de cargas de IA","azure","Suscripción autorizada · recursos de IA existentes",
[
("soc",0,1,"person","Analista / instructor","Portal Azure","Solo inspección"),
("inventory",1,1,"agent","Inventario IA","Foundry / AI resources","Recursos autorizados"),
("plan",2,0,"shield","Environment settings","Estado de plan AI Services","No activar sin aprobación"),
("defender",2,1,"dashboard","Defender for Cloud","Data & AI security dashboard","Cobertura y postura"),
("finding",3,1,"shield","Hallazgos disponibles","Recomendaciones / alertas","Recurso y severidad"),
("owner",3,2,"check","Plan de remediación","Acción · responsable · fecha","Validar evaluación"),
],
[("soc","inventory","control","inspecciona"),("inventory","defender","evidence","inventario"),("plan","defender","control","cobertura"),("defender","finding","evidence","evalúa"),("finding","owner","evidence","prioriza")],
"El inventario y la cobertura permiten priorizar riesgos de IA reales.",
"Sin señales, registrar pendiente; Defender XDR del MCT no es Defender for Cloud.")
add("17","AKS, ACR y Defender for Containers","azure","Suscripción autorizada · AKS / ACR de práctica",
[
("admin",0,1,"person","Instructor","Portal Azure","Revisar dependencias"),
("identity",1,0,"identity","Identidad kubelet","Autorización pull ACR","Rol según modo del registro"),
("aks",1,1,"container","Azure Kubernetes Service","Pods / workloads","Pull de imagen"),
("network",2,0,"network","Red de ACR","Selected networks / PE","Validar conectividad"),
("acr",2,1,"container","Azure Container Registry","Repositorios de imágenes","Admin user: deshabilitado¹"),
("defender",3,1,"shield","Defender for Containers","Cobertura según plan","Recomendaciones / hallazgos"),
("events",1,2,"log","Events de AKS","Pull correcto / ImagePullBackOff","Inspeccionar pods"),
("result",3,2,"check","Evidencia","Inventario AKS y ACR","Estado de seguridad"),
],
[("admin","aks","control","revisa"),("identity","aks","control","identidad"),("aks","acr","data","pull"),("network","acr","control","red"),("acr","defender","optional","cobertura"),("aks","events","evidence","events"),("defender","result","evidence","estado")],
"AKS usa identidad autorizada para descargar imágenes, no usuario admin.",
"¹ Deshabilitar admin user solo si no hay dependencias; Defender y PE dependen del entorno.")
add("18","Protección de aplicaciones web y APIs","azure","Suscripción autorizada · WAF, APIM y Web App de lab",
[
("client",0,1,"person","Cliente web / API","HTTPS","Petición normal o fixture"),
("policy",1,0,"shield","WAF policy","Detection: registra","Prevention: bloquea coincidencias"),
("waf",1,1,"shield","Gateway / Front Door","WAF existente","Entrada web de práctica"),
("apim",2,1,"api","API Management","Subscription required","Llave autorizada"),
("entra",3,0,"identity","Microsoft Entra ID","App registration de Azure","Autenticación de App Service"),
("app",3,1,"app","Azure App Service","Authentication requerida","Backend / access restrictions"),
("events",1,2,"log","WAF logs / métricas","Coincidencia de regla","Validar modo"),
("blocked",3,2,"lock","Acceso directo","Restringido por red","Solo ruta autorizada"),
],
[("client","waf","data","HTTPS"),("policy","waf","control","modo"),("waf","apim","optional","si integrado"),("apim","app","data","API"),("entra","app","control","identidad"),("waf","events","evidence","logs"),("app","blocked","evidence","prueba")],
"WAF filtra entrada; APIM controla API; App Service exige identidad y red.",
"Topología objetivo: validar si WAF y APIM están encadenados realmente; no asumir integración.")
add("19","Defender CSPM: postura y rutas de ataque","azure","Suscripción autorizada · Defender for Cloud",
[
("soc",0,1,"person","Analista de seguridad","Portal Azure","Solo suscripción autorizada"),
("assets",1,1,"cloud","Inventario de recursos","Activos y exposición","Evaluaciones disponibles"),
("plan",2,0,"shield","Plan CSPM","Configuración de cobertura","No activar plan pago"),
("cspm",2,1,"dashboard","Defender CSPM","Secure Score / Compliance","Cloud security explorer"),
("attack",3,1,"network","Attack path analysis","Activo expuesto → objetivo","Secret scanning si existe"),
("govern",3,2,"check","Gobernanza","Owner y fecha objetivo","Seguimiento / reevaluación"),
],
[("soc","assets","control","revisa"),("assets","cspm","evidence","evalúa"),("plan","cspm","control","cobertura"),("cspm","attack","evidence","prioriza"),("attack","govern","evidence","remedia")],
"Priorizar según exposición, impacto y contexto; no solo por cantidad de alertas.",
"Attack paths y secret scanning son condicionales al plan y datos; no exponer secretos.")
add("20","Seguridad de agentes: Entra Agent ID y XDR","mct","Directorio MCT · entorno Copilot Studio existente",
[
("admin",0,0,"person","Instructor","Entra / admin center","Verificar licencia y alcance"),
("user",0,1,"person","Usuario autorizado","Agente de laboratorio","Sin nueva capacidad"),
("identity",1,0,"identity","Microsoft Entra Agent ID","Identidad propia del agente","Inventario si disponible"),
("agent",1,1,"agent","Copilot Studio","Agente existente","Canales / seguridad"),
("policy",2,0,"shield","Conditional Access","Solo agente exacto","Agent 365 / E7 si requerido"),
("access",2,1,"api","Recursos autorizados","Permisos efectivos","Alcance del agente"),
("xdr",3,1,"shield","Defender XDR","Agent inventory / identidad","Blast radius si disponible"),
("review",3,2,"check","Revisión de seguridad","Identidad · alcance · señales","Restaurar cambios autorizados"),
],
[("admin","identity","control","revisa"),("user","agent","data","chat"),("identity","agent","control","identidad"),("agent","access","data","según permiso"),("policy","access","optional","si elegible"),("access","xdr","optional","señales"),("xdr","review","evidence","investiga")],
"Identidad, controles y alcance de acceso del agente son capas diferentes.",
"Sin licencia Agent ID / CA o telemetría, inspección solamente; no usar All agents ni otro tenant.")
add("21","Sentinel: ingestión, investigación y automatización","azure","Suscripción autorizada · workspace Sentinel del directorio Azure",
[
("soc",0,1,"person","Analista SOC","Portal Sentinel / Defender","Investiga sin cruzar tenants"),
("xdr",1,0,"shield","Defender XDR","Solo fuente autorizada","Del mismo contexto"),
("activity",1,1,"log","Azure Activity","Operaciones ARM","Data connector"),
("law",2,1,"database","Log Analytics workspace","Microsoft Sentinel","Ingestión / tablas"),
("kql",3,1,"dashboard","KQL e incidentes","AzureActivity / incidentes","Si existen datos"),
("automation",3,2,"shield","Automation rule","Filtro incidente de lab","Created / updated"),
("playbook",2,2,"app","Logic Apps playbook","Acción aprobada y limitada","Historial de ejecución"),
],
[("soc","activity","control","consulta"),("activity","law","evidence","conector"),("law","kql","data","KQL"),("kql","automation","control","trigger"),("automation","playbook","data","ejecuta")],
"Recolectar → investigar → automatizar en un workspace de prueba.",
"XDR es opcional y solo del mismo contexto autorizado; no vincular el tenant Copilot a otro directorio.")
# Optional XDR source connects via separate adjacent node to the workspace.
D["21"]["nodes"].append(("connector",2,0,"api","Data connectors","Azure Activity / XDR","Fuente autorizada"))
D["21"]["edges"].extend([("xdr","connector","optional","si autorizado"),("connector","law","evidence","ingestión")])
add("22","Security Copilot: investigación fundamentada","mct","Directorio MCT · capacidad incluida, solo si está habilitada",
[
("soc",0,1,"person","Analista SOC","Cuenta con rol autorizado","Prompt de incidente de lab"),
("capacity",1,0,"cloud","Capacidad incluida","Default Security Copilot","Workspace verificado"),
("copilot",1,1,"agent","Security Copilot","Sesión de investigación","Recibe contexto del prompt"),
("plugins",2,1,"api","Plugins Microsoft","Permisos / fuentes","Solo datos autorizados"),
("xdr",3,1,"shield","Defender XDR","Incidente de prueba MCT","Evidencia si existe"),
("answer",1,2,"file","Respuesta fundamentada","Hechos e hipótesis","Citas / preguntas abiertas"),
("check",2,2,"check","Validación humana","Contrastar portal / evidencia","Solo lectura"),
("decision",3,2,"person","Decisión del analista","Acciones bajo autorización","Sin respuesta automática"),
],
[("soc","copilot","data","prompt"),("capacity","copilot","control","acceso"),("copilot","plugins","data","consulta"),("plugins","xdr","optional","fuente"),("copilot","answer","evidence","respuesta"),("answer","check","data","verifica"),("check","decision","data","decisión")],
"Copilot asiste; el analista confirma las fuentes antes de actuar.",
"No adquirir SCU ni vincular Sentinel de otro directorio. Si no hay capacidad, detenerse.")

# Refinamientos de semántica: las señales y las simulaciones no son rutas de datos.
def move(id, node, col, row):
    d=D[id]; d["nodes"]=[(n[0],col,row,*n[3:]) if n[0]==node else n for n in d["nodes"]]
move("03","whatif",1,2);move("03","logs",2,2)
D["03"]["edges"]=[e for e in D["03"]["edges"] if e[1] not in ("whatif","logs")]+[("entra","whatif","evidence","simulación"),("ca","logs","evidence","resultado")]
D["07"]["explanation"]="Purge Protection impide purgar objetos eliminados durante la retención; no es requisito de Recover."
D["10"]["edges"].append(("defender","storage","optional","cobertura"))
D["10"]["explanation"]="Defender se inspecciona por separado; funciones y alertas dependen del plan, no se garantizan."
move("12","dns",3,1)
D["12"]["edges"]=[e for e in D["12"]["edges"] if e[0]!="watch"]+[("watch","vm","evidence","IP flow"),("dns","vm","control","resuelve")]
D["12"]["explanation"]="DNS privado vinculado al Spoke. IP flow verify sobre la VM. Firewall y UDR son solo conceptuales."
D["12"]["nodes"]=[(n[0],n[1],n[2],n[3],n[4],n[5].replace("DNS¹","DNS"),n[6]) for n in D["12"]["nodes"]]
# A policy authorizes or rejects an ARM call; access to vault data is a separate operation.
D["05"]["nodes"]=[(*n[:5],"RBAC habilitado","Endpoint de datos") if n[0]=="vault" else n for n in D["05"]["nodes"]]
D["10"]["edges"]=[("storage","defender","optional","cobertura") if e[0]=="defender" else e for e in D["10"]["edges"]]
D["12"]["edges"]=[("client","hub","optional","inspección") if e[0]=="client" else e for e in D["12"]["edges"]]

add("23","JIT: acceso administrativo temporal","azure","Suscripción autorizada · VM privada y NSG de práctica",
[
("admin",0,1,"person","Administrador","Origen simulado /32","Ventana de 1 hora"),
("defender",1,1,"shield","Defender for Servers P2","JIT si plan habilitado","No activar plan desde script"),
("nsg",2,1,"network","NSG de VM","TCP 22: regla temporal","Sin IP pública"),
("vm",3,1,"vm","VM Ubuntu Gen2","Trusted Launch","Secure Boot / vTPM"),
("audit",1,2,"log","Activity log","Solicitud y configuración","Registro si disponible"),
("probe",2,2,"check","Network Watcher","IP flow verify","Deny / Allow / Deny"),
],
[("admin","defender","control","solicita"),("defender","nsg","optional","si P2"),("nsg","vm","control","filtra"),("defender","audit","evidence","audita"),("nsg","probe","evidence","simula")],
"Un permiso temporal y de origen limitado reduce la exposición administrativa.",
"La prueba verifica reglas NSG; no demuestra una conexión SSH real. VM sin IP pública.")
add("24","Azure Arc: administrar un servidor híbrido","azure","Suscripción autorizada · recurso Arc en grupo de práctica",
[
("server",0,1,"vm","Servidor externo","VM desechable compatible","No usar portátil instructor"),
("agent",0,2,"agent","Connected Machine agent","Instalación manual","Salida HTTPS"),
("arc",1,2,"cloud","Azure Arc","Recurso HybridCompute","Estado Connected"),
("arm",2,2,"api","Azure Resource Manager","Inventario / RBAC","Grupo aislado"),
("policy",2,1,"shield","Azure Policy","Machine Configuration","Solo revisar disponibilidad"),
("portal",3,2,"dashboard","Portal Azure","Agente, SO, estado","Evidencia de conexión"),
],
[("server","agent","control","instala"),("agent","arc","optional","HTTPS"),("arc","arm","data","registra"),("policy","arm","optional","gobierna"),("arm","portal","evidence","muestra")],
"Un servidor externo puede aparecer como recurso administrado en Azure.",
"Arc no convierte el servidor en una VM Azure; extensiones y planes pueden facturar.")
add("25","Defender for Servers: cobertura y vulnerabilidades","azure","Suscripción autorizada · análisis de solo lectura",
[
("soc",0,1,"person","Analista","Revisa plan autorizado","No activa servicios"),
("vm",1,1,"vm","VM de Demo 23","Servidor de práctica","Inventario / exposición"),
("plan",2,0,"shield","Defender for Servers","Free / P1 / P2","Cobertura por recurso"),
("scan",2,1,"shield","Evaluación de servidor","MDE / agentless","Según plan y cobertura"),
("findings",3,1,"dashboard","Recomendaciones","Vulnerabilidades / estado","Evidencia disponible"),
("review",3,2,"check","Priorización","Impacto + exposición","Owner y verificación"),
],
[("soc","vm","control","consulta"),("vm","scan","optional","evaluación"),("plan","scan","control","cobertura"),("scan","findings","evidence","hallazgos"),("findings","review","evidence","prioriza")],
"Diferenciar licencia, cobertura, recomendación, vulnerabilidad y alerta.",
"Sin hallazgos no equivale a servidor seguro; comprobar permisos, cobertura y tiempo.")
add("26","Cifrado SSE: claves de plataforma vs cliente","azure","Suscripción autorizada · dos discos vacíos independientes",
[
("admin",0,1,"person","Operador Azure","RBAC alcance del vault","Sin exportar claves"),
("vault",1,1,"key","Azure Key Vault","RSA 2048 / CMK","Purge Protection"),
("des",2,1,"shield","Disk Encryption Set","Managed identity","Crypto Service Encryption User"),
("cmk",3,1,"database","Disco CMK","SSE con clave propia","Sin adjuntar"),
("pmk",3,0,"database","Disco PMK","SSE clave de plataforma","Sin adjuntar"),
("check",3,2,"check","Evidencia ARM","encryption.type / DES ID","Comparar dos discos"),
],
[("admin","vault","control","crea clave"),("vault","des","control","autoriza MI"),("des","cmk","control","referencia"),("cmk","check","evidence","valida"),("pmk","cmk","optional","comparar")],
"Los dos discos están cifrados en reposo; cambia quién controla la clave.",
"SSE no equivale a cifrado en host ni Trusted Launch; no modificar discos de VM existentes.")
