# AB-650 · Centro de demos

## Validar una demo antes de empezar

Desde la página de la demo, selecciona **Descargar Test-DemoRequisitos.ps1** si lo necesitas por separado, o usa **Copiar preparación** para descargarlo junto a los archivos del curso y el comando que muestra esa página. El archivo es autónomo y comprueba las dependencias locales de esa demo, incluida la importación de módulos y la disponibilidad de comandos. Los enlaces de descarga de PowerShell guardan directamente el archivo .ps1 en la carpeta de descargas configurada en el navegador (también desde el visor local y sin conexión); no abren el código dentro de la demo. Para ubicar todos los recursos en la carpeta del curso, utiliza **Copiar preparación**.

**Mantenimiento del repositorio:** si editas un script .ps1 enlazado desde un HTML, ejecuta `.\scripts\Build-WebDownloads.ps1` desde la raíz y publica también `lab-download.js`. Puedes validar la correspondencia con `.\scripts\Build-WebDownloads.ps1 -Check`.

Desde la raíz AB-650 de esta edición, también puedes ejecutar el archivo directamente en Windows PowerShell 5.1 de 64 bits:

~~~powershell
.\Test-DemoRequisitos.ps1 -Demo '02.01'
~~~

Si falta un módulo, la versión es incompatible o la importación falla, el validador muestra el diagnóstico y pregunta si autorizas instalar/actualizar para CurrentUser desde PSGallery. Responder S realiza un intento y vuelve a validar; N o Enter conserva el estado actual. Los módulos OK nunca se reinstalan.

El identificador se normaliza: por ejemplo, 02.1, 2-1 y 02.01 son equivalentes. Sin argumentos se muestra un menu con los nombres de las demos, **Todos** y **Salir**. No se solicita conectar al tenant.

~~~powershell
# Mostrar el menu
.\Test-DemoRequisitos.ps1

# Listar sin validar ni instalar
.\Test-DemoRequisitos.ps1 -Listar

# Comprobar una demo: acepta 03.1
.\Test-DemoRequisitos.ps1 -Demo 03.1

# Autorizar instalacion/reparacion de modulos pendientes sin preguntas
.\Test-DemoRequisitos.ps1 -Demo 03.1 -Instalar

# Solo validar, sin preguntas ni instalaciones (automatizacion)
.\Test-DemoRequisitos.ps1 -Demo 03.1 -SoloValidar

# Validacion global previa al curso (pregunta por cada pendiente)
.\Test-DemoRequisitos.ps1 -Demo Todos

# Preparar las dependencias de todos los demos (requiere autorizacion)
.\Test-DemoRequisitos.ps1 -Demo Todos -Instalar
~~~

**Diagnostico:** OK = modulo importado y comandos disponibles; FALTANTE = no visible en esta consola; VERSION = no hay una version compatible; INCOMPATIBLE = el modulo importa pero falta un comando o parametro; IMPORTACION = no logra cargar; VALIDACION = fallo o timeout del proceso aislado. Los mensajes incluyen la accion recomendada y el resumen final. Las versiones de Graph se mantienen fijadas en 2.41.2 para los scripts de estas demos.

El modo predeterminado ofrece instalación interactiva solamente para resultados FALTANTE, VERSION, INCOMPATIBLE o IMPORTACION. -Instalar autoriza los intentos sin preguntas; -SoloValidar no pregunta ni instala. Las instalaciones son desde PSGallery oficial para CurrentUser, sin alterar el tenant ni la política de ejecución; no se eliminan versiones anteriores. Graph sigue en 2.41.2. SharePoint instala la última versión estable que cumpla el mínimo; al reparar otros servicios no fijados se comprueba la última estable. La validación importa la ruta de la versión elegible más alta y se repite en un proceso limpio después de intentar instalar.

**Recuperación del instalador (v2.3.1):** se selecciona PowerShellGet 2.2.x estable con PackageManagement 1.4.x, sin cargar las versiones beta o preview por defecto. Si ese motor falla, se intenta PSResourceGet de Windows PowerShell; si no está disponible, se utiliza PSResourceGet de PowerShell 7.4+ como descargador, con destino explícito a `Documents\WindowsPowerShell\Modules` del usuario. Las tres rutas consultan exclusivamente PSGallery oficial, preservan la versión exacta de Graph y no desinstalan versiones anteriores. El validador no cambia el host de las demos: siempre revalida desde Windows PowerShell 5.1. [Documentación oficial](https://learn.microsoft.com/powershell/gallery/powershellget/update-powershell-51). Si continúa fallando, no se insiste automáticamente: informa el diagnóstico y devuelve 1. No se intentan reparar fallos de host o de validación mediante una instalación.

**Compatibilidad SharePoint (v2.3.2):** si el cmdlet Connect-SPOService está disponible pero no admite UseSystemBrowser, se informa un aviso y las demos 02.04/02.05 utilizan la conexión interactiva sin ese parámetro. La autenticación y el acceso se prueban antes de continuar; los módulos faltantes o incompatibles siguen ofreciendo instalación. [Microsoft Learn](https://learn.microsoft.com/powershell/module/sharepoint-online/connect-sposervice).

**Perfil único del instructor:** en el índice configura el dominio y el alias real de la cuenta administradora (sin @). El alias se transmite solamente a los campos de administrador de las demos; los usuarios de prueba conservan sus configuraciones propias. Si abres una demo directamente, completa su alias real sin asumir que es `admin`.

**Rutas de ejecución:** los comandos PowerShell visibles con scripts versionados se anclan automáticamente a la raíz real del curso (editable en Paso 0), incluso cuando se abren desde otra carpeta. Usa Copiar para obtener la preparación completa: si falta un archivo, lo descarga desde main sin reemplazar los archivos existentes. Los datos, variables y conexiones requeridos por un paso deben existir en la misma sesión.

**Inicio recomendado y copia verificada (Windows):** cierra el visor anterior y su consola. Desde la raíz del curso, ejecuta `Start-AB650.cmd` (Python 3.8+). El visor muestra **Portapapeles Windows v2** y un botón **Probar copia** en todas las demos. Pulsa ese botón, abre Bloc de notas y pega: debe aparecer `AB650-COPY-OK-v2`. También puedes comprobar desde PowerShell con `(Get-Clipboard -Raw) -ceq 'AB650-COPY-OK-v2'`. El resultado esperado es `True`.

Cada bloque utiliza primero Windows PowerShell en modo STA con el portapapeles persistente de Windows Forms y comprueba que el contenido coincide después de cerrar el proceso. Si falla, prueba la API Win32 y vuelve a verificar. Solo se muestra «Copiado y verificado» si la comparación es exacta (normalizando finales de línea). Nunca se devuelve el contenido del portapapeles al navegador, solo el resultado de la comprobación. El servidor escucha únicamente en 127.0.0.1 y exige origen y token de sesión. No ejecuta los bloques.

Si el portapapeles sigue fallando, pulsa **Abrir en Bloc de notas** en el aviso o cuadro de copia. Se abre un archivo de texto temporal con el bloque completo para revisarlo y copiarlo con Ctrl+A, Ctrl+C. También puedes descargar el .txt. No se ejecuta por abrirlo. Los archivos temporales se intentan eliminar al detener el visor. Desde HTML directo, se intenta copiar con selección nativa del navegador y luego Clipboard API; si no se puede comprobar, no se anuncia éxito verificado. La ruta recomendada es el visor local. Si el puerto está ocupado, se elige otro y se muestra su URL. Deja la consola abierta y detén el servidor con Ctrl+C.

**Opción sin portapapeles:** si Windows no pega ni texto de prueba, selecciona el botón **Preparar sin portapapeles** en el aviso de un comando. El visor guarda ese bloque como texto en `%LOCALAPPDATA%\AB650\Bloque-pendiente.txt` (reemplaza el pendiente anterior solo con ese clic). En la consola del lab ejecuta `. .\Invoke-AB650Bloque.ps1` desde la raíz del curso, o usa la ruta absoluta al asistente si cambiaste de carpeta. El asistente muestra todo el bloque y exige escribir `EJECUTAR`; si cancelas, no ejecuta nada. La ejecución usa la sesión actual, manteniendo variables y conexiones. No requiere copiar, pegar ni bajar la ejecución de seguridad. No prepares datos secretos; elimina el pendiente si ya no lo necesitas.

Para DNS en modo simulacion usa -Demo 01.02 -Simulacion. La autenticacion, licencias y permisos del tenant se comprueban al conectar en cada demo.

Entrenamiento Certero · Perú.

## Validación obligatoria de requisitos

Antes de ejecutar una demo, abre una sesión limpia con `powershell.exe -NoProfile` y valida solo el perfil que utilizarás. La validación comprueba versiones instaladas y, con `-Import`, que el módulo realmente cargue y publique su comando principal.

```powershell
Set-Location "RUTA\AB-650\Entrenamiento-Certero-diciembre-2026"

# Elige el perfil de la demo:
.\scripts\Test-Requisitos.ps1 -Profile Graph -Import
.\scripts\Test-Requisitos.ps1 -Profile Exchange -Import
.\scripts\Test-Requisitos.ps1 -Profile Teams -Import
.\scripts\Test-Requisitos.ps1 -Profile SharePoint -Import
```

Como alternativa al nuevo -Instalar, puedes usar el instalador por perfil. No mezcles Graph, Exchange, Teams y SharePoint en la misma sesión:

```powershell
.\scripts\Install-Requisitos.ps1 -Profile Exchange -WhatIf
.\scripts\Install-Requisitos.ps1 -Profile Exchange -Confirm
```

Las versiones mínimas y las versiones probadas están centralizadas en `requirements.psd1`. También se comprueban PowerShell 5.1, proceso x64, .NET Framework 4.7.2 o posterior y la política de ejecución. El instalador no cambia la política automáticamente. Por defecto usa la versión probada; `-UseMinimumVersion` permite una versión posterior compatible. Después de instalar, cierra la consola, abre otra con `powershell.exe -NoProfile` y repite la validación con `-Import`.


## Interfaz de presentación (estilo SC-500)

El índice central usa tarjetas por laboratorio, filtros y búsqueda. Define el tenant una vez; el dominio se propaga por la URL a cada demo. El visor único mantiene las 34 demos juntas: desde **Abrir demo** puedes elegir cualquiera en el menú lateral, recorrer anterior/siguiente, marcar presentada y volver al índice. No abras los archivos HTML de cada demo por separado; `index.html` es el único punto de entrada. Puedes abrir directamente una demo *dentro del índice* con un fragmento como `index.html#demo=02.01`. Usa **Marcar presentada** para el seguimiento docente local; no implica que una operación haya sido validada en el tenant.

En cada demo, **Guía de ejecución** muestra su progreso y navegación por pasos. Selecciona **Paso a paso** para reducir el scroll o **Todos los pasos** para revisar el guion completo. Los formularios, comandos, guías gráficas y comprobaciones originales se conservan. El seguimiento se guarda en el navegador cuando el almacenamiento local está disponible. No se ejecuta ningún comando desde la página.

## Preparación para cada alumno

1. No es necesario clonar el repositorio para empezar. Si tienes una copia Git, revisa `git status` y actualiza con `git pull --ff-only origin main` únicamente si no hay cambios locales pendientes. No uses `git reset --hard`. El siguiente bloque crea la raíz del curso y descarga solo archivos faltantes de la rama main; no sobrescribe los existentes.
2. Abre Windows PowerShell con `powershell.exe -NoProfile`. Desde cualquier ubicación inicia el curso usando el bloque siguiente; indica la ruta completa que deseas usar para `AB-650\Entrenamiento-Certero-diciembre-2026` (Enter usa la ruta habitual):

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
    'lab-00/demo-01-licencias/README.md',
    'lab-00/demo-01-licencias/index.html',
    'lab-00/demo-01-licencias/scripts/01-Inventario.ps1',
    'lab-00/demo-01-licencias/scripts/02-LiberarE5.ps1',
    'lab-00/demo-02-identidades/.gitignore',
    'lab-00/demo-02-identidades/README.md',
    'lab-00/demo-02-identidades/config.example.json',
    'lab-00/demo-02-identidades/index.html',
    'lab-00/demo-02-identidades/scripts/Preparar-Identidades.ps1',
    'lab-00/demo-03-roles/README.md',
    'lab-00/demo-03-roles/index.html',
    'lab-00/demo-03-roles/scripts/01-Prepare.ps1',
    'lab-00/demo-03-roles/scripts/02-Detect.ps1',
    'lab-00/demo-03-roles/scripts/03-Remediate.ps1',
    'lab-00/demo-03-roles/scripts/04-Validate.ps1',
    'lab-00/demo-03-roles/scripts/Invoke-RoleDemo.ps1',
    'lab-00/demo-04-sharepoint/.gitignore',
    'lab-00/demo-04-sharepoint/README.md',
    'lab-00/demo-04-sharepoint/index.html',
    'lab-00/demo-04-sharepoint/scripts/Invoke-SharePointDemo.ps1',
    'lab-00/demo-05-auditoria/README.md',
    'lab-00/demo-05-auditoria/index.html',
    'lab-00/demo-05-auditoria/scripts/Invoke-AuditDemo.ps1',
    'lab-01/delivery/labs/LAB-01.md',
    'lab-01/demo-01-configuracion/README.md',
    'lab-01/demo-01-configuracion/index.html',
    'lab-01/demo-01-configuracion/scripts/Invoke-OrganizationBaseline.ps1',
    'lab-01/demo-02-dns/README.md',
    'lab-01/demo-02-dns/index.html',
    'lab-01/demo-02-dns/scripts/Invoke-DnsSpfDemo.ps1',
    'lab-01/demo-03-licencias-grupos/README.md',
    'lab-01/demo-03-licencias-grupos/index.html',
    'lab-01/demo-03-licencias-grupos/scripts/Invoke-GroupLicensingDemo.ps1',
    'lab-01/demo-04-service-health/README.md',
    'lab-01/demo-04-service-health/index.html',
    'lab-01/demo-04-service-health/scripts/Invoke-ServiceHealthDemo.ps1',
    'lab-01/demo-05-backup/README.md',
    'lab-01/demo-05-backup/index.html',
    'lab-01/demo-05-backup/scripts/Invoke-BackupRecoveryDemo.ps1',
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
    'lab-03/demo-01-onboarding/README.md',
    'lab-03/demo-01-onboarding/data/new-hires.csv',
    'lab-03/demo-01-onboarding/index.html',
    'lab-03/demo-01-onboarding/scripts/Invoke-Onboarding.ps1',
    'lab-03/demo-02-grupos-errores/README.md',
    'lab-03/demo-02-grupos-errores/data/new-hires.csv',
    'lab-03/demo-02-grupos-errores/index.html',
    'lab-03/demo-02-grupos-errores/scripts/Invoke-GroupsDemo.ps1',
    'lab-03/demo-03-contactos-b2b/README.md',
    'lab-03/demo-03-contactos-b2b/index.html',
    'lab-03/demo-03-contactos-b2b/scripts/Invoke-ExternalDemo.ps1',
    'lab-03/demo-04-unidades-administrativas/README.md',
    'lab-03/demo-04-unidades-administrativas/index.html',
    'lab-03/demo-04-unidades-administrativas/scripts/Invoke-AdministrativeUnitDemo.ps1',
    'lab-03/demo-05-pim/README.md',
    'lab-03/demo-05-pim/index.html',
    'lab-03/demo-05-pim/scripts/Invoke-PimDemo.ps1',
    'lab-03/demo-05-pim/scripts/Restore-PimDemo.ps1',
    'lab-04/.gitignore',
    'lab-04/README.md',
    'lab-04/delivery/LAB-04.md',
    'lab-04/demo-01-metodos-sspr/README.md',
    'lab-04/demo-01-metodos-sspr/index.html',
    'lab-04/demo-01-metodos-sspr/scripts/Get-AuthenticationReadiness.ps1',
    'lab-04/demo-02-acceso-condicional/README.md',
    'lab-04/demo-02-acceso-condicional/index.html',
    'lab-04/demo-02-acceso-condicional/scripts/Invoke-ReportOnlyPolicy.ps1',
    'lab-04/demo-03-defender-politicas/README.md',
    'lab-04/demo-03-defender-politicas/index.html',
    'lab-04/demo-03-defender-politicas/scripts/Get-MailProtectionScope.ps1',
    'lab-04/demo-04-investigacion/README.md',
    'lab-04/demo-04-investigacion/data/case-finance.json',
    'lab-04/demo-04-investigacion/index.html',
    'lab-04/demo-04-investigacion/scripts/Show-InvestigationCase.ps1',
    'lab-04/lab04.css',
    'lab-04/lab04.js',
    'lab-05/.gitignore',
    'lab-05/README.md',
    'lab-05/data/Finance-Test-Only.txt',
    'lab-05/data/Retention-Test-Only.txt',
    'lab-05/data/SIT-Match.txt',
    'lab-05/data/SIT-NearMiss.txt',
    'lab-05/data/dlp-dspm-case.json',
    'lab-05/delivery/LAB-05.md',
    'lab-05/demo-01-clasificacion/README.md',
    'lab-05/demo-01-clasificacion/index.html',
    'lab-05/demo-01-clasificacion/scripts/Test-SensitivePattern.ps1',
    'lab-05/demo-02-dlp-retencion/README.md',
    'lab-05/demo-02-dlp-retencion/index.html',
    'lab-05/demo-02-dlp-retencion/scripts/Show-DlpEvidenceCase.ps1',
    'lab-05/scripts/Get-PurviewSnapshot.ps1',
    'lab-06/.gitignore',
    'lab-06/README.md',
    'lab-06/data/connector-case.json',
    'lab-06/data/copilot-readiness.json',
    'lab-06/data/cowork-credits.csv',
    'lab-06/delivery/LAB-06.md',
    'lab-06/demo-01-readiness/README.md',
    'lab-06/demo-01-readiness/index.html',
    'lab-06/demo-01-readiness/scripts/Get-CopilotReadiness.ps1',
    'lab-06/demo-02-configuracion-connectors/README.md',
    'lab-06/demo-02-configuracion-connectors/index.html',
    'lab-06/demo-02-configuracion-connectors/scripts/Inspect-ConnectorAcl.ps1',
    'lab-06/demo-03-cowork/README.md',
    'lab-06/demo-03-cowork/index.html',
    'lab-06/demo-03-cowork/scripts/Measure-CoworkCredits.ps1',
    'lab-07/.gitignore',
    'lab-07/README.md',
    'lab-07/data/agents-case.json',
    'lab-07/delivery/LAB-07.md',
    'lab-07/demo-01-agent-id/README.md',
    'lab-07/demo-01-agent-id/index.html',
    'lab-07/demo-01-agent-id/scripts/Get-AgentIdentityEvidence.ps1',
    'lab-07/demo-02-registry-tools/README.md',
    'lab-07/demo-02-registry-tools/index.html',
    'lab-07/demo-02-registry-tools/scripts/Show-RegistryDecisions.ps1',
    'lab-07/demo-03-inventario/README.md',
    'lab-07/demo-03-inventario/index.html',
    'lab-07/demo-03-inventario/scripts/Inspect-AgentInventory.ps1',
    'lab-07/demo-04-disponibilidad/README.md',
    'lab-07/demo-04-disponibilidad/index.html',
    'lab-07/demo-04-disponibilidad/scripts/Test-AgentAccessMatrix.ps1',
    'lab-07/demo-05-operacion-ia/README.md',
    'lab-07/demo-05-operacion-ia/index.html',
    'lab-07/demo-05-operacion-ia/scripts/Get-AIOperationEvidence.ps1',
    'lab-advanced.js',
    'lab-download.js',
    'lab-interface.css',
    'lab-interface.js',
    'requirements.psd1',
    'scripts/Build-WebDownloads.ps1',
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
$ab650Folder = $ab650Root
Set-Location -LiteralPath $ab650Folder -ErrorAction Stop
Get-Location
Start-Process .\index.html
}
```

3. En el panel aplica **tu dominio real** y elige el demo. Cada demo muestra su ruta, requisitos y Paso 0; los botones de copia preparan la carpeta desde cualquier ubicación. Usa ese bloque en cada ventana nueva. Si abres la página en línea, especifica la carpeta raíz local o déjala en blanco para que PowerShell la solicite. El bloque del índice prepara el curso completo; los de cada demo preparan su laboratorio y los recursos comunes.
4. Ejecuta lectura/validación antes de una acción de escritura. Usa una sesión por servicio/actor cuando el demo lo indique. Mantén variables en la sesión entre pasos y conserva los archivos locales para limpieza. No publiques claves, códigos, archivos de configuración o estado.

| Mensaje | Qué comprobar |
|---|---|
| Script no reconocido | Paso 0 y `Test-Path -LiteralPath '.\scripts\archivo.ps1'`; no ejecutar desde otro laboratorio. |
| Archivo o CSV faltante | Revisa la carpeta y actualiza el repositorio; usa el archivo de entrada especificado. |
| Get-MgUser no reconocido | Comprueba el módulo Microsoft.Graph.Users; instala si está autorizado y abre una consola limpia. |
| No connection available | Conecta de nuevo al servicio correcto, comprueba la identidad y continúa en esa misma ventana. |
| 404 de un UPN | Confirma el UPN exacto en el inventario; no uses el ejemplo como si fuera una cuenta. |
| Licencias insuficientes | Revisa pendientes frente a disponibles; no fuerces ni retires asignaciones de terceros. |
| 403, MFA, consentimiento o servicio degradado | Revisa permisos, identidad, políticas y Service Health; no elimines controles para avanzar. |

## Iniciar el panel

Ejecuta la preparación anterior (o actualiza tu copia Git), abre esta carpeta en PowerShell y ejecuta:

```powershell
Start-Process .\index.html
```

En el índice único, introduce el prefijo o dominio real `.onmicrosoft.com` y selecciona **Aplicar a las 34 demos**. El tenant se propaga a cada demo, cuyo campo queda de solo lectura; no necesitas volver a escribirlo. Usa **Cambiar tenant** en la barra del visor para modificar el valor global. El dominio se conserva localmente en el navegador y en el fragmento de navegación de esta página; no publiques la URL con un dominio real. Cambiar el tenant del índice no cambia las conexiones PowerShell existentes: desconecta y autentícate nuevamente en el entorno autorizado. Los alias y otras opciones locales siguen siendo configurables.

El índice central permite seleccionar los demos disponibles y abrirlos dentro del mismo panel. No requiere servidor local; para ejecutar comandos de Microsoft Graph o Exchange Online necesitas conectividad y un entorno autorizado de práctica.

## Demos del Lab 0

| Demo | Estado | Acceso |
|---|---|---|
| 00.1 Diagnóstico y licencias | Disponible | [Guía y scripts](lab-00/demo-01-licencias/README.md) |
| 00.2 Usuarios y grupos | Disponible | [Guía y scripts](lab-00/demo-02-identidades/README.md) |
| 00.3 Roles administrativos | Disponible | [Guía y scripts](lab-00/demo-03-roles/README.md) |
| 00.4 SharePoint Online | Disponible | [Guía y scripts](lab-00/demo-04-sharepoint/README.md) |
| 00.5 Auditoría con Purview | Disponible (evidencia sujeta a ingesta) | [Guía y scripts](lab-00/demo-05-auditoria/README.md) |

## Demos del Lab 1

| Demo | Estado | Acceso |
|---|---|---|
| 01.1 Configuración organizacional | Disponible (lectura y simulación) | [Guía y scripts](lab-01/demo-01-configuracion/README.md) |
| 01.2 Dominios y DNS | Disponible (lectura y simulación) | [Guía y scripts](lab-01/demo-02-dns/README.md) |
| 01.3 Licencias por grupos | Disponible (escenario dedicado y reversible) | [Guía y scripts](lab-01/demo-03-licencias-grupos/README.md) |
| 01.4 Service Health y conectividad | Disponible (lectura y simulación) | [Guía y scripts](lab-01/demo-04-service-health/README.md) |
| 01.5 Backup y recuperación | Disponible (inspección y simulación local) | [Guía y scripts](lab-01/demo-05-backup/README.md) |

## Demos del Lab 2

| Demo | Estado | Acceso |
|---|---|---|
| 02.1 Buzones compartidos | Disponible (apertura y entrega verificadas; guía renovada con portal, PowerShell, diagnóstico y reinicio) | [Guía y scripts](lab-02/demo-01-buzones/README.md) |
| 02.2 Teams y canales privados | Disponible (membresía y sitio confirmados) | [Guía y scripts](lab-02/demo-02-teams/README.md) |
| 02.3 Copilot en reuniones | Disponible (configuración y retirada verificadas; uso de IA no probado) | [Guía y scripts](lab-02/demo-03-copilot/README.md) |
| 02.4 SharePoint y permisos excesivos | Disponible (configuración, acceso a biblioteca y remediación verificados; denegación visual posterior pendiente) | [Guía y scripts](lab-02/demo-04-sharepoint-permisos/README.md) |
| 02.5 Descubrimiento de Copilot | Disponible (consultas de solo lectura y simulación; no activa RCD) | [Guía y scripts](lab-02/demo-05-rcd/README.md) |

## Demos del Lab 3

| Demo | Estado | Acceso |
|---|---|---|
| 03.1 Alta masiva de identidades | Disponible; operaciones base verificadas | [Guía y scripts](lab-03/demo-01-onboarding/README.md) |
| 03.2 Grupos de seguridad y errores | Disponible; operaciones base verificadas | [Guía y scripts](lab-03/demo-02-grupos-errores/README.md) |
| 03.3 Contactos externos e invitados B2B | Híbrido; invitación no confirmada | [Guía y scripts](lab-03/demo-03-contactos-b2b/README.md) |
| 03.4 Unidades administrativas y Helpdesk | Disponible; alcance, prueba y reinicio verificados | [Guía y scripts](lab-03/demo-04-unidades-administrativas/README.md) |
| 03.5 PIM y acceso temporal | Disponible; ciclo real validado, restauración pendiente de prueba | [Guía y scripts](lab-03/demo-05-pim/README.md) |

## Demos del Lab 4

| Demo | Estado | Acceso |
|---|---|---|
| 04.1 Métodos de autenticación, passkeys y SSPR | Preparada; lectura PowerShell y configuración por portal | [Guía y scripts](lab-04/demo-01-metodos-sspr/README.md) |
| 04.2 Conditional Access Report-only | Preparada; creación y retirada acotadas, sin enforcement | [Guía y scripts](lab-04/demo-02-acceso-condicional/README.md) |
| 04.3 Defender for Office 365 | Preparada; inventario y configuración acotada por portal | [Guía y scripts](lab-04/demo-03-defender-politicas/README.md) |
| 04.4 Investigación y capacitación | Preparada; evidencia sintética y borrador por portal | [Guía y scripts](lab-04/demo-04-investigacion/README.md) |

[Plan instructor y laboratorio individual](lab-04/delivery/LAB-04.md) · [Resumen Lab 4 y límites E5](lab-04/README.md). Pendientes de prueba integral contra tenant autorizado. No se crean políticas efectivas de acceso condicional ni se envían campañas.

## Demos del Lab 5 al 7

| Demo | Tema | Tiempo | Guía |
|---|---|---:|---|
| 05.01 | Purview: clasificación y etiquetas de sensibilidad | 20 min | [Guía y scripts](lab-05/demo-01-clasificacion/README.md) |
| 05.02 | DLP, retención y DSPM | 35 min | [Guía y scripts](lab-05/demo-02-dlp-retencion/README.md) |
| 06.01 | Preparación y piloto de Microsoft 365 Copilot | 10 min | [Guía y scripts](lab-06/demo-01-readiness/README.md) |
| 06.02 | Configuración de Copilot, extensibilidad y conectores | 20 min | [Guía y scripts](lab-06/demo-02-configuracion-connectors/README.md) |
| 06.03 | Copilot Cowork: acceso, capacidad y créditos | 30 min | [Guía y scripts](lab-06/demo-03-cowork/README.md) |
| 07.01 | Agent ID, patrocinador y ciclo de vida | 30 min | [Guía y scripts](lab-07/demo-01-agent-id/README.md) |
| 07.02 | Agent Registry, solicitudes y herramientas | 20 min | [Guía y scripts](lab-07/demo-02-registry-tools/README.md) |
| 07.03 | Agent 365: inventario, propiedad y riesgo | 15 min | [Guía y scripts](lab-07/demo-03-inventario/README.md) |
| 07.04 | Disponibilidad, instalación, uso compartido y datos | 10 min | [Guía y scripts](lab-07/demo-04-disponibilidad/README.md) |
| 07.05 | Operación de IA: adopción, costes y Service Health | 10 min | [Guía y scripts](lab-07/demo-05-operacion-ia/README.md) |

**200 min** oficiales de práctica: Lab 5 (55), Lab 6 (60), Lab 7 (85). Preparados y pendientes de validación integral en tenant. Las lecturas PowerShell no modifican el entorno; las prácticas por portal están acotadas o simuladas. No se activa facturación de Cowork ni se conceden herramientas/permisos globales.

[Guía Lab 5](lab-05/README.md) · [Guía Lab 6](lab-06/README.md) · [Guía Lab 7](lab-07/README.md)

[Timing exacto del resto del curso, clases 4–7](TIMING-RESTO-CURSO.md).

Los nuevos demos se incorporarán al panel conforme estén preparados. Las páginas individuales se mantienen para que sean reutilizables. No publiques información del tenant, cuentas reales ni credenciales.


## PowerShell y versión gráfica

Los 34 demos incluyen apoyos visuales organizados por paso; la demo 02.01 muestra los comandos nativos de PowerShell como ruta principal y la alternativa gráfica desplegable del portal en cada paso, junto con automatización opcional. En cada página abre **Versión gráfica** o **Apoyo visual** bajo el paso; el botón *Mostrar todas las rutas gráficas* despliega las rutas de navegación y las evidencias. Los enlaces dirigen a los centros de administración reales y documentación oficial. No se muestran pantallas falsas de Microsoft 365. Los pasos de preparación local, diagnóstico parcial y simulación se identifican expresamente; nunca se repite una escritura en ambas modalidades. Para pasos con estado/respaldos, usa un solo ciclo de ejecución y verificación.
