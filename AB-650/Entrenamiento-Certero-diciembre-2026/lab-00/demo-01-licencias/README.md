# AB-650 · Demo 00.1 — Diagnóstico y administración de licencias

## Paso 0 — Ubicación y comprobación previa (obligatorio)

**Carpeta relativa a la raíz del curso:** `lab-00\demo-01-licencias`. No importa en qué carpeta se instaló el repositorio; no copies rutas de otra máquina. Abre Windows PowerShell 5.1 con `powershell.exe -NoProfile` (salvo que el demo indique otra versión). Ejecuta el siguiente bloque completo desde cualquier carpeta. Escribe la ruta absoluta de la raíz del curso (Enter usa la predeterminada). Si falta, se crea; los scripts y datos faltantes se descargan sin reemplazar archivos locales. Alternativamente, desde el panel local, usa **Ver preparación completa**; detecta la raíz y los botones de los pasos incluyen descarga y comprobación.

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
$ab650Folder = Join-Path $ab650Root 'lab-00\demo-01-licencias'
Set-Location -LiteralPath $ab650Folder -ErrorAction Stop
Get-Location
foreach ($ab650Module in @('Microsoft.Graph.Authentication','Microsoft.Graph.Users','Microsoft.Graph.Identity.DirectoryManagement','Microsoft.Graph.Users.Actions')) {
    if (!(Get-Module -ListAvailable -Name $ab650Module)) { Write-Warning "Modulo faltante: $ab650Module. Revisa los requisitos antes de continuar." }
}
}
```

Si aparece un módulo faltante, instálalo solo con autorización: `Install-Module -Name <nombre> -Scope CurrentUser -Repository PSGallery` (sustituye el marcador por el nombre). No cambies globalmente la política de ejecución ni ignores errores. Si hay conflicto de ensamblados, usa una ventana limpia por servicio y repite Paso 0. Después de comprobar la ubicación, los scripts se ejecutan con `.\scripts\...` desde esta carpeta. Todas las variables y funciones de pasos previos deben permanecer en la misma sesión; al cambiar de ventana repite los pasos de conexión e inicialización. Confirma siempre la identidad y tenant antes de aplicar. Los archivos de estado y configuraciones locales no deben publicarse.

**Prerrequisito específico:** Inventario antes de retirar. Selecciona un UPN existente y autorizado; nunca uses prueba01 como supuesto. No retires licencias heredadas por grupo ni la propia cuenta.

Edición de entrega — Entrenamiento Certero, Perú. Guía docente en español. [Plantilla maestra reutilizable](https://github.com/frevar1975/training-templates/tree/main/AB-650/lab-00/template/demo-01-licencias). Duración sugerida: 15–20 minutos. **No es el Lab 0 oficial completo**: prepara el tenant antes de configurar usuarios, grupos, SharePoint y auditoría.

## Ejecutar
Descomprime el ZIP y abre `index.html` directamente en el navegador. No requiere servidor ni conexión para visualizar el contenido. Los comandos sí requieren acceso a Microsoft Graph e Internet. El checklist se guarda localmente en el navegador cuando lo permite.

## Requisitos
- Windows PowerShell 5.1 o PowerShell 7.
- Microsoft.Graph.Authentication, Microsoft.Graph.Users, Microsoft.Graph.Identity.DirectoryManagement, Microsoft.Graph.Users.Actions (este último solo para la retirada).
- Una cuenta autorizada. Las consultas piden User.Read.All y Organization.Read.All. La retirada solicita LicenseAssignment.ReadWrite.All y requiere autorización administrativa.
- Sustituye el dominio de ejemplo por tu dominio y confirma las cuentas exactas. Utiliza un entorno autorizado para las prácticas del alumnado. E5 Developer está restringido al desarrollo y pruebas de aplicaciones; no es una licencia general de capacitación.

## Scripts
Desde la carpeta del proyecto, en PowerShell:

```powershell
$tenant = (Read-Host 'Dominio real del tenant autorizado').Trim()
if ($tenant -notmatch '^[A-Za-z0-9][A-Za-z0-9-]*(?:\.[A-Za-z0-9][A-Za-z0-9-]*)+$' -or $tenant -match '^(tu-tenant|yourtenant|your-tenant)\.') { throw 'Dominio no valido o de ejemplo.' }
.\scripts\01-Inventario.ps1 -TenantDomain $tenant
```

Vista previa: no realiza cambios, muestra solo usuarios con asignación directa del SKU seleccionado. Sustituye los UPN de ejemplo por cuentas autorizadas.

```powershell
$upn = (Read-Host 'UPN exacto de una cuenta existente autorizada para liberar E5').Trim()
if ($upn -notlike "*@$tenant" -or $upn -eq (Get-MgContext).Account) { throw 'UPN fuera del escenario o cuenta conectada.' }
Get-MgUser -UserId $upn -Property Id,DisplayName,UserPrincipalName -ErrorAction Stop | Select-Object DisplayName,UserPrincipalName
.\scripts\02-LiberarE5.ps1 -TenantDomain $tenant -UserPrincipalNames @($upn)
```

Aplicación deliberada: agrega `-Apply`. Confirma cada retirada. También se admite `-WhatIf` con `-Apply` para simular las operaciones. El script omite la propia cuenta conectada y las asignaciones heredadas de grupos; no elimina usuarios ni otros SKU.

Antes de ejecutar, verifica continuidad del acceso, retención y datos relevantes; retirar licencias puede deshabilitar servicios y afectar la conservación de correo. No compartas contraseñas, tokens, UPN reales ni identificadores de tenant en GitHub.

## Escenario didáctico (datos ficticios)
Ejemplo: 25 licencias totales, 18 asignadas antes y 14 después de retirar 4 asignaciones directas autorizadas; 11 libres al final. Estas cifras son inventadas para ejemplificar el concepto, no corresponden a un tenant real. Los scripts se deben revisar y probar en un entorno controlado antes de aplicar cambios.

## Referencias oficiales
- [Instalar Microsoft Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/installation)
- [Autenticación](https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands)
- [Asignar o retirar licencias](https://learn.microsoft.com/microsoft-365/admin/manage/remove-licenses-from-users)
- [Set-MgUserLicense](https://learn.microsoft.com/powershell/module/microsoft.graph.users.actions/set-mguserlicense)
- [Términos de Microsoft 365 Developer](https://learn.microsoft.com/office/developer-program/terms-and-conditions)


## Alternativa gráfica por paso

Abre el portal indicado con la identidad de laboratorio correspondiente. Las rutas son guías de navegación, no capturas de un tenant; los nombres pueden cambiar según idioma, licenciamiento, roles y despliegue del servicio. **Para cada escritura usa una sola modalidad.** Si la ruta por script conserva IDs, marcas o respaldos, no intercales cambios de la ruta visual sin reconciliar el estado; completa la limpieza con el mismo flujo. “Parcial” y “Simulación” no reproducen todos los efectos del comando; se indican sus límites.

### Paso 1 — Preparar equipo (Preparación local)

- **Ruta:** Explorador / simulador local → Explorador de archivos → Carpeta del demo → Windows PowerShell.
- **En pantalla:** Ubica index.html y scripts; abre una consola nueva. Revisa los módulos con el comando de este paso: no hay equivalente de inventario en los centros de administración.
- **Evidencia:** Archivos presentes; versión y módulos comprobados por PowerShell.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 2 — Comprobar identidad (Parcial)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Microsoft Entra → Información general → Cuenta activa.
- **En pantalla:** Abre el portal e inicia sesión como administrador del laboratorio. Mira la cuenta del menú superior y el directorio actual. Esto no concede ni comprueba scopes de Graph.
- **Evidencia:** La cuenta y el directorio corresponden al tenant configurado.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 3 — Identificar organización (Lectura)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Entra ID → Información general → Información básica.
- **En pantalla:** Revisa nombre, identificador del tenant y dominio principal; abre Nombres de dominio personalizados o Microsoft 365 > Configuración > Dominios para contrastar los dominios.
- **Evidencia:** Nombre y dominio esperados; en el informe no mostrar IDs reales.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 4 — Inventariar licencias (Lectura)

- **Ruta:** [Microsoft 365 admin center](https://admin.cloud.microsoft/) → Facturación / Billing → Licencias / Licenses → Producto E5.
- **En pantalla:** Selecciona el producto exacto y revisa licencias asignadas y disponibles; confirma que es el SKU de práctica.
- **Evidencia:** Totales coherentes con el inventario; no se amplía la capacidad.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 5 — Localizar usuario (Lectura)

- **Ruta:** [Microsoft 365 admin center](https://admin.cloud.microsoft/) → Usuarios → Usuarios activos → Usuario → Licencias y aplicaciones.
- **En pantalla:** Busca la cuenta por UPN exacto; revisa estado, producto y origen de la asignación en Facturación > Licencias.
- **Evidencia:** Cuenta existente y origen directo o por grupo identificado.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 6 — Liberar una licencia (Acción alternativa)

- **Ruta:** [Microsoft 365 admin center](https://admin.cloud.microsoft/) → Facturación → Licencias → Producto exacto → Asignaciones directas.
- **En pantalla:** Solo tras autorización, identifica una asignación directa de la cuenta ficticia, usa la acción de desasignación y confirma. Nunca retires licencias de producción, por grupo o de tu sesión activa.
- **Evidencia:** La asignación directa desaparece; no se elimina la cuenta.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).

### Paso 7 — Verificar capacidad (Lectura)

- **Ruta:** [Microsoft 365 admin center](https://admin.cloud.microsoft/) → Facturación → Licencias → Producto E5.
- **En pantalla:** Actualiza la página y revisa consumidas/disponibles; verifica también al usuario en Usuarios activos.
- **Evidencia:** Capacidad recuperada si no hay otro cambio simultáneo.
- [Documentación oficial: Administración de licencias de usuarios](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/assign-licenses-to-users).
