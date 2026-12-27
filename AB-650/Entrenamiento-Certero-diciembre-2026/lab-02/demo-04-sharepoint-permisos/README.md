# AB-650 · Demo 02.4 — SharePoint y permisos excesivos

## Paso 0 — Ubicación y comprobación previa (obligatorio)

**Carpeta relativa a la raíz del curso:** `lab-02\demo-04-sharepoint-permisos`. No importa en qué carpeta se instaló el repositorio; no copies rutas de otra máquina. Abre Windows PowerShell 5.1 con `powershell.exe -NoProfile` (salvo que el demo indique otra versión). Ejecuta el siguiente bloque completo desde cualquier carpeta. Escribe la ruta absoluta de la raíz del curso (Enter usa la predeterminada). Si falta, se crea; los scripts y datos faltantes se descargan sin reemplazar archivos locales. Alternativamente, desde el panel local, usa **Ver preparación completa**; detecta la raíz y los botones de los pasos incluyen descarga y comprobación.

```powershell
. {
$ab650Root = (Read-Host 'Ruta COMPLETA de la raiz AB-650 del curso (Enter = C:\clases\training-delivery\AB-650\Entrenamiento-Certero-diciembre-2026)').Trim().Trim([char]34)
if ([string]::IsNullOrWhiteSpace($ab650Root)) { $ab650Root = 'C:\clases\training-delivery\AB-650\Entrenamiento-Certero-diciembre-2026' }
if ($ab650Root -notmatch '^(?:[A-Za-z]:[\\/]|\\\\[^\\]+\\[^\\]+)') { throw 'Indica una ruta absoluta de Windows.' }
if ($PSVersionTable.PSVersion -lt [version]'5.1') { throw 'Se requiere PowerShell 5.1 o posterior.' }
if (!(Test-Path -LiteralPath $ab650Root -PathType Container)) {
    try { [IO.Directory]::CreateDirectory($ab650Root) | Out-Null } catch { throw }
    Write-Host "[OK] Carpeta creada: $ab650Root" -ForegroundColor Green
}
$ab650BaseUrl = 'https://raw.githubusercontent.com/frevar1975/training-delivery/main/AB-650/Entrenamiento-Certero-diciembre-2026/'
$ab650Files = @(
    'README.md',
    'TIMING-RESTO-CURSO.md',
    'Test-DemoRequisitos.ps1',
    'index.html',
    'lab-02/delivery/labs/LAB-02.md',
    'lab-02/demo-01-buzones/README.md',
    'lab-02/demo-01-buzones/index.html',
    'lab-02/demo-01-buzones/scripts/Invoke-SharedMailboxDemo.ps1',
    'lab-02/demo-02-teams/README.md',
    'lab-02/demo-02-teams/index.html',
    'lab-02/demo-02-teams/scripts/Invoke-PrivateChannelDemo.ps1',
    'lab-02/demo-03-copilot/README.md',
    'lab-02/demo-03-copilot/index.html',
    'lab-02/demo-03-copilot/scripts/Invoke-CopilotMeetingPolicyDemo.ps1',
    'lab-02/demo-04-sharepoint-permisos/README.md',
    'lab-02/demo-04-sharepoint-permisos/index.html',
    'lab-02/demo-04-sharepoint-permisos/scripts/Copy-FinanceDocument.ps1',
    'lab-02/demo-04-sharepoint-permisos/scripts/Invoke-SharePointPermissionsDemo.ps1',
    'lab-02/demo-05-rcd/README.md',
    'lab-02/demo-05-rcd/index.html',
    'lab-02/demo-05-rcd/scripts/Get-RcdReadiness.ps1',
    'lab-04/lab04.css',
    'lab-04/lab04.js',
    'lab-advanced.js',
    'lab-download.js',
    'lab-interface.css',
    'lab-interface.js',
    'requirements.psd1',
    'scripts/Install-Requisitos.ps1',
    'scripts/Test-Requisitos.ps1'
)
foreach ($ab650File in $ab650Files) {
    $ab650Dest = Join-Path $ab650Root ($ab650File.Replace('/',[char]92))
    if (Test-Path -LiteralPath $ab650Dest -PathType Leaf) { continue }
    if (Test-Path -LiteralPath $ab650Dest) { throw "No es un archivo: $ab650Dest" }
    try { [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($ab650Dest)) | Out-Null } catch { throw }
    $ab650Tmp = $ab650Dest + '.' + [guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri ($ab650BaseUrl + $ab650File) -UseBasicParsing -OutFile $ab650Tmp -ErrorAction Stop
        [IO.File]::Move($ab650Tmp,$ab650Dest)
        Write-Host "[OK] Descargado: $ab650File" -ForegroundColor Green
    } catch {
        throw "No se pudo descargar $ab650File desde GitHub. $($_.Exception.Message)"
    } finally {
        if (Test-Path -LiteralPath $ab650Tmp -PathType Leaf) { Remove-Item -LiteralPath $ab650Tmp -Force }
    }
}
Write-Host "[OK] Archivos disponibles; se conservaron los existentes." -ForegroundColor Green
$ab650Folder = Join-Path $ab650Root 'lab-02\demo-04-sharepoint-permisos'
Set-Location -LiteralPath $ab650Folder -ErrorAction Stop
Get-Location
foreach ($ab650Module in @('Microsoft.Online.SharePoint.PowerShell','Microsoft.Graph.Authentication')) {
    if (!(Get-Module -ListAvailable -Name $ab650Module)) { Write-Warning "Modulo faltante: $ab650Module. Revisa los requisitos antes de continuar." }
}
}
```

Si aparece un módulo faltante, instálalo solo con autorización: `Install-Module -Name <nombre> -Scope CurrentUser -Repository PSGallery` (sustituye el marcador por el nombre). No cambies globalmente la política de ejecución ni ignores errores. Si hay conflicto de ensamblados, usa una ventana limpia por servicio y repite Paso 0. Después de comprobar la ubicación, los scripts se ejecutan con `.\scripts\...` desde esta carpeta. Todas las variables y funciones de pasos previos deben permanecer en la misma sesión; al cambiar de ventana repite los pasos de conexión e inicialización. Confirma siempre la identidad y tenant antes de aplicar. Los archivos de estado y configuraciones locales no deben publicarse.

**Prerrequisito específico:** Dos ventanas independientes: A SharePoint y B Graph. Ejecuta Paso 0 en ambas. Para copiar el documento, comprueba el sitio origen y el archivo; no vuelvas a cargar si ya existe sin revisar.


## Objetivo

Demostrar con un sitio de comunicación y un documento ficticio cómo los permisos de SharePoint pueden conceder acceso excesivo, corregirlos y volver a preparar la demostración sin eliminar grupos o usuarios. No es una prueba de descubrimiento real con Copilot; es una adaptación de la parte de permisos del laboratorio. Incluye ambos sitios de la tarea oficial: LAB2-Finance (sitio de equipo privado asociado a un grupo de Microsoft 365) y AB650-Finance-Review (sitio de comunicación con los grupos del ejercicio).

## Abrir la página

Desde esta carpeta:

~~~powershell
Start-Process .\index.html
~~~

Introduce el dominio y alias del administrador. Los comandos se actualizan sin almacenar contraseñas. Trabaja con dos ventanas de Windows PowerShell 5.1 independientes, situadas en esta carpeta. Instala los módulos únicamente si faltan; verifica el inicio de sesión antes de aplicar cambios. Usa exclusivamente un tenant y cuentas de laboratorio autorizados. El usuario de la consola debe tener permisos de administrador de SharePoint y del sitio dedicado.

## Libreto docente: problema → solución → demo

Usa el botón **Vista de clase** (activo al abrir) para proyectar el contenido con tipografía del curso, diagramas, objetivos de negocio y preguntas. Cada paso contiene **Comandos y procedimiento técnico**, inicialmente plegado; ábrelo para ejecutar el bloque manualmente. **Vista técnica** despliega los comandos y oculta las tarjetas teóricas. La navegación paso a paso y el progreso son los originales.

- Paso 1: autenticación frente a autorización; verifica la raíz del tenant.
- Paso 2: mínimo privilegio; interpreta la línea base real de Finance e Internal.
- Paso 3: contrasta sitio de equipo privado y sitio de comunicación; verifica ambos documentos.
- Paso 4: concede Read temporalmente para ejemplificar el exceso de permisos.
- Paso 5: contrasta el permiso asignado con la prueba de acceso de Diego.
- Paso 6: retira solo Read, preservando las membresías.
- Paso 7: prueba positiva con Patti y negativa con Diego; investiga rutas adicionales.
- Paso 8: vuelve a la línea base y cierra la exposición.

Los diagramas son explicaciones del escenario, no un tablero conectado a Microsoft 365. La salida del instructor confirmó Inspect, Prepare y Status; los pasos posteriores se deben demostrar y registrar en el tenant. Los scripts mantienen la confirmación explícita YES, ahora aceptando mayúsculas/minúsculas y espacios antes o después de la palabra. También muestran encabezados de fase y el resultado de los grupos, sin alterar la salida de objetos ni las comprobaciones de seguridad.

**Fuentes de teoría:** [Grupos y permisos de SharePoint](https://learn.microsoft.com/sharepoint/modern-experience-sharing-permissions), [Protección de datos y permisos de Copilot](https://learn.microsoft.com/copilot/microsoft-365/architecture-data-protection-auditing), [Gobernanza de SharePoint para Copilot](https://learn.microsoft.com/sharepoint/sharepoint-copilot-best-practices).

## Ventana A: preparar SharePoint

~~~powershell
$tenant = (Read-Host 'Dominio real del tenant autorizado').Trim()
if ($tenant -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*(?:\.[A-Za-z0-9][A-Za-z0-9-]*)+$' -or $tenant -match '^(tu-tenant|yourtenant|your-tenant)\.') { throw 'Dominio no valido o de ejemplo.' }
$prefix = $tenant.Split(".")[0]
$adminAlias = (Read-Host 'Alias REAL del administrador (sin @)').Trim()
if ($adminAlias -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$') { throw 'Introduce el alias real de tu cuenta administradora.' }
$admin = "$adminAlias@$tenant"
$spoAdminUrl = "https://$($prefix)-admin.sharepoint.com"

.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Connect -Reconnect

.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Inspect
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Prepare
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Status
~~~

Cada acción del script importa el módulo si está instalado, comprueba la conexión mediante una lectura de la raíz exacta del tenant y, si falta, abre el inicio de sesión interactivo. Usa `UseSystemBrowser` solo si la versión del módulo lo admite. Selecciona la cuenta administradora indicada; la comprobación de la raíz verifica el tenant, no el UPN de la sesión SPO. Usa `-Reconnect` para seleccionar otra cuenta o forzar el inicio de sesión. No se modifica ningún recurso si no se verifica la conexión. `Connect` solo conecta; `Inspect` muestra URL, plantilla y propietario sin modificar nada. Prepare verifica el UPN real y los grupos existentes antes de pedir confirmación; no cambia un propietario existente. Prepare solicita confirmación y crea o identifica solamente AB650-Finance-Review. Crea los dos grupos de SharePoint, verifica propiedad y membresías y deja Finance con Read e Internal sin Read. Para un sitio nuevo el grupo Internal se crea inicialmente con Read porque New-SPOSiteGroup requiere un nivel; se retira antes de incorporar sus miembros. Si hay grupos, propietarios, niveles o miembros inesperados, revisa manualmente; no cambies sitios ajenos al laboratorio.

## Ventana B: crear el sitio de equipo privado y copiar el documento a ambos sitios con Graph

~~~powershell
$tenant = (Read-Host 'Dominio real del tenant autorizado').Trim()
if ($tenant -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*(?:\.[A-Za-z0-9][A-Za-z0-9-]*)+$' -or $tenant -match '^(tu-tenant|yourtenant|your-tenant)\.') { throw 'Dominio no valido o de ejemplo.' }
$adminAlias = (Read-Host 'Alias REAL del administrador (sin @)').Trim()
if ($adminAlias -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$') { throw 'Introduce el alias real de tu cuenta administradora.' }
$admin = "$adminAlias@$tenant"
Connect-MgGraph -TenantId $tenant -Scopes 'User.Read','Group.ReadWrite.All','Sites.ReadWrite.All' -ContextScope Process -ErrorAction Stop

.\scripts\Copy-FinanceDocument.ps1 -Tenant $tenant -Admin $admin
~~~

El documento ficticio debe existir previamente en el sitio raíz, biblioteca predeterminada, ruta A365Lab/documents/finance/Contoso_Finance_Policy.docx. El script conecta a Graph si falta una sesión delegada con la cuenta y los ámbitos requeridos; comprueba /me y la raíz del tenant antes de cualquier cambio. Prepara el grupo privado LAB2-Finance y espera su sitio asociado, verifica AB650-Finance-Review, y copia el documento a las dos bibliotecas predeterminadas sin sobrescribir. Si el grupo existe, comprueba privacidad, propietario y membresías; nunca cambia un grupo existente inesperado. La creación y las cargas solicitan confirmación. El script comprueba nombre, ID, descarga y SHA-256 del XML principal de Word. No confundir igualdad de XML principal con igualdad binaria completa. Los archivos temporales de la ejecución se eliminan al terminar.

El resultado esperado son dos filas (LAB2-Finance y AB650-Finance-Review), ambas con XMLPrincipalIdentico=True. Si la aprovisionación todavía no termina, repite la misma operación sin crear grupos duplicados. En el centro de administración, Active sites debe mostrar ambos sitios. [Laboratorio oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP1/02-enable-collaboration-govern-content.html).

## Ventana A: demostración reversible

~~~powershell
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Begin
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Status
~~~

- Abre el sitio como administrador y Comprueba permisos (Check Permissions) de Diego Siciliani: Read mediante AB650-Review-Internal.
- En una ventana InPrivate nueva con Diego, intenta abrir la biblioteca y el documento de laboratorio. Si falla, verifica la identidad, los permisos efectivos y la propagación; no otorgues permisos directos adicionales.
- Regresa a la ventana A, no a Graph.

~~~powershell
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Remediate
.\scripts\Invoke-SharePointPermissionsDemo.ps1 -Tenant $tenant -Admin $admin -Action Status
~~~

- Verifica que Finance conserve Read y que Internal no tenga niveles de permiso; Diego y Nestor deben seguir en Internal.
- Comprueba permisos efectivos de Diego y Patti y prueba acceso desde una sesión nueva. Otras asignaciones, permisos directos o vínculos pueden afectar la autorización: los roles de los dos grupos no prueban por sí solos el acceso efectivo total.
- En cada nueva clase, ejecuta Begin (confirmación YES), demuestra el problema y termina con Remediate. No restaures Read al terminar.

## Evidencia y límites

El ensayo confirmó la creación del sitio, los grupos y miembros (Patti en Finance; Diego y Nestor en Internal), la copia del documento del Lab 0 (17.400 y 17.780 bytes; mismo SHA-256 del XML principal), Check Permissions de Diego con Read concedido por Internal, acceso a la biblioteca tras volver a iniciar sesión, retirada de Read, conservación de miembros, restauración deliberada y segunda retirada. Finance conservó Read. La última comprobación visual de denegación después de remediar quedó pendiente. No se probó el descubrimiento con Copilot ni se confirmó la apertura del DOCX como Diego. Los scripts integrados no han sido ejecutados de principio a fin: validarlos con las cuentas de ejemplo en cada tenant.

## Referencias

- [Conexión a SharePoint Online](https://learn.microsoft.com/powershell/module/sharepoint-online/connect-sposervice)
- [New-SPOSite](https://learn.microsoft.com/powershell/module/sharepoint-online/new-sposite)
- [New-SPOSiteGroup](https://learn.microsoft.com/powershell/module/sharepoint-online/new-spositegroup)
- [Set-SPOSiteGroup](https://learn.microsoft.com/powershell/module/sharepoint-online/set-spositegroup)
- [Descargar driveItem](https://learn.microsoft.com/graph/api/driveitem-get-content?view=graph-rest-1.0)
- [Cargar driveItem](https://learn.microsoft.com/graph/api/driveitem-put-content?view=graph-rest-1.0)
- [Diagnosticar acceso denegado](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/error-403-forbidden)


## Alternativa gráfica por paso

Abre el portal indicado con la identidad de laboratorio correspondiente. Las rutas son guías de navegación, no capturas de un tenant; los nombres pueden cambiar según idioma, licenciamiento, roles y despliegue del servicio. **Para cada escritura usa una sola modalidad.** Si la ruta por script conserva IDs, marcas o respaldos, no intercales cambios de la ruta visual sin reconciliar el estado; completa la limpieza con el mismo flujo. “Parcial” y “Simulación” no reproducen todos los efectos del comando; se indican sus límites.

### Paso 1 — Conectar a administración (Parcial)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Microsoft 365 admin center → Centros de administración → SharePoint → Active sites.
- **En pantalla:** Inicia sesión con el administrador SharePoint. Verifica el dominio del sitio; módulo y Connect-SPOService son preparaciones exclusivas PowerShell.
- **Evidencia:** Centro accesible con el tenant correcto.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 2 — Crear sitio y grupos (Acción alternativa)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Active sites → Create → Communication site → AB650-Finance-Review → Permisos del sitio → Permisos avanzados.
- **En pantalla:** Crea el sitio solo si falta y luego grupos AB650-Review-Finance y AB650-Review-Internal. Agrega Patti a Finance y Diego/Nestor a Internal. Finance Read; Internal sin Read en la línea base. Usa permisos avanzados y conserva la membresía, no compartas directamente el sitio con Diego.
- **Evidencia:** Sitio dedicado y grupos/membresías exactos; Finance Read, Internal sin nivel.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 3 — Copiar documento (Acción alternativa)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Sitio raíz → Documentos → A365Lab/documents/finance → Contoso_Finance_Policy.docx → Copiar a.
- **En pantalla:** En Active sites, crea Team site (Standard team) LAB2-Finance si no existe, Privacy Private, con tu administrador real como propietario. Descarga el DOCX del sitio raíz y carga una copia en Documentos de LAB2-Finance y otra en Documentos de AB650-Finance-Review. No agregues miembros de prueba al sitio privado. No sobrescribir si existe; abrir ambas para comparar. La comprobación XML SHA-256 requiere el script.
- **Evidencia:** Documento visible en destino; comprobación visual no certifica identidad del XML.
- [Documentación oficial: Uso compartido de archivos](https://support.microsoft.com/en-gb/sharepoint/sharepoint-sharing-and-permissions/share-sharepoint-files-or-folders).

### Paso 4 — Conceder exposición controlada (Acción alternativa)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → AB650-Finance-Review → Configuración → Permisos del sitio → Permisos avanzados → AB650-Review-Internal.
- **En pantalla:** Selecciona el grupo de prueba, asigna Read mediante Grant Permissions/Edit User Permissions según estado. Si el grupo sin roles no aparece, resuélvelo por nombre desde el diálogo. No concedas Edit ni accesos directos.
- **Evidencia:** Internal Read, Finance sigue Read.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 5 — Validar acceso antes (Lectura)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Permisos avanzados → Check Permissions → Diego Siciliani; sesión InPrivate → Documentos.
- **En pantalla:** Comprueba Read por Internal y abre el documento como Diego en sesión propia. Revisa propagación y permisos efectivos si falla.
- **Evidencia:** Lectura por membresía; captura sin datos sensibles.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 6 — Retirar permiso excesivo (Acción alternativa)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Permisos avanzados → AB650-Review-Internal → Remove User Permissions o Edit User Permissions.
- **En pantalla:** Retira solo el nivel Read del grupo en ese sitio. Conserva el grupo, sus miembros y el permiso de Finance. Si hay otros niveles, detente antes de retirar.
- **Evidencia:** Internal sin Read y Finance Read.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 7 — Validar después (Lectura)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Permisos avanzados → Check Permissions → Diego; Patti → Sesión InPrivate.
- **En pantalla:** Verifica los dos usuarios; Diego no debería obtener acceso por Internal y Patti conserva lectura por Finance. Comprueba asignaciones alternativas/links.
- **Evidencia:** Separación real de permisos; no asumir denegación si existe otra ruta.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).

### Paso 8 — Repetición del escenario (Acción alternativa)

- **Ruta:** [SharePoint (desde Microsoft 365)](https://admin.cloud.microsoft/) → Permisos avanzados → Grant Permissions → AB650-Review-Internal.
- **En pantalla:** Solo al comenzar otra práctica vuelve a dar Read a Internal y verifica; retíralo al cierre. No recrees el sitio, grupos o documento.
- **Evidencia:** Ciclo controlado reproducible.
- [Documentación oficial: Permisos de sitio](https://learn.microsoft.com/en-us/sharepoint/customize-sharepoint-site-permissions).
