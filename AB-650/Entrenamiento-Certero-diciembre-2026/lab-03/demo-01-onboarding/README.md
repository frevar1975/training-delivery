# Demo 03.1 — Alta masiva de identidades

## Paso 0 — Ubicación y comprobación previa (obligatorio)

**Carpeta relativa a la raíz del curso:** `lab-03\demo-01-onboarding`. No importa en qué carpeta se instaló el repositorio; no copies rutas de otra máquina. Abre PowerShell 7 con `pwsh -NoProfile` (recomendado). Ejecuta el siguiente bloque completo desde cualquier carpeta. Escribe la ruta absoluta de la raíz del curso (Enter usa la predeterminada). Si falta, se crea; los scripts y datos faltantes se descargan sin reemplazar archivos locales. Alternativamente, desde el panel local, usa **Ver preparación completa**; detecta la raíz y los botones de los pasos incluyen descarga y comprobación.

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
$ab650Folder = Join-Path $ab650Root 'lab-03\demo-01-onboarding'
Set-Location -LiteralPath $ab650Folder -ErrorAction Stop
Get-Location
foreach ($ab650Module in @('Microsoft.Graph.Authentication','Microsoft.Graph.Users')) {
    if (!(Get-Module -ListAvailable -Name $ab650Module)) { Write-Warning "Modulo faltante: $ab650Module. Revisa los requisitos antes de continuar." }
}
}
```

Si aparece un módulo faltante, instálalo solo con autorización: `Install-Module -Name <nombre> -Scope CurrentUser -Repository PSGallery` (sustituye el marcador por el nombre). No cambies globalmente la política de ejecución ni ignores errores. Si hay conflicto de ensamblados, usa una ventana limpia por servicio y repite Paso 0. Después de comprobar la ubicación, los scripts se ejecutan con `.\scripts\...` desde esta carpeta. Todas las variables y funciones de pasos previos deben permanecer en la misma sesión; al cambiar de ventana repite los pasos de conexión e inicialización. Confirma siempre la identidad y tenant antes de aplicar. Los archivos de estado y configuraciones locales no deben publicarse.

**Prerrequisito específico:** El CSV data/new-hires.csv es el insumo. Valida antes de crear; las cuentas permanecen deshabilitadas según el escenario.


Validación CSV, creación de cuentas deshabilitadas y verificación por Object ID.

## Abrir guía

Desde la carpeta de este demo (realiza Paso 0): `Start-Process .\index.html`.

O desde la carpeta del demo: `Start-Process .\index.html`.

Introduce el dominio real en el índice o en la página. No utilices el marcador de ejemplo. Los botones de copia preparan la carpeta automáticamente. No ingreses credenciales en la página.

## PowerShell

Requisitos: tenant de práctica autorizado, PowerShell 7 recomendado, módulos Microsoft.Graph.Authentication y Microsoft.Graph.Users. Si hay conflictos de autenticación/ensamblados, abre una sesión con `pwsh -NoProfile`. Inspecciona el script antes de ejecutarlo.

Desde la carpeta del demo, ejecuta cada modo por separado. Los modos de escritura requieren `-Apply` y confirmación explícita. Sustituye los marcadores locales:

```powershell
$tenant = Read-Host 'Dominio real .onmicrosoft.com'
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode Setup -InstallMissing
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode List
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode Validate
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode Inventory
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode Create -Apply
& '.\scripts\Invoke-Onboarding.ps1' -Tenant $tenant -Mode Verify
```

Las rutas mostradas ya corresponden a la carpeta del demo.

## Evidencia y límites

El script actualizado requiere prueba en el tenant de práctica antes de impartirlo. Setup detecta e instala solo módulos faltantes de una versión compatible común; List usa Get-MgUser con User.Read.All. Create solicita User.ReadWrite.All, utiliza New-MgUser y exige confirmación CREAR. El reporte CSV por usuario se guarda en `%LOCALAPPDATA%\AB650\Reports\03.01`, sin contraseñas. Los fallos de inventario bloquean la escritura; los fallos de creación/verificación se registran por fila. Las cuentas se preservan para los siguientes ejercicios; si existen, se reutilizan solo si coinciden con el escenario. No modifiques el CSV de cinco alias.

## Explicación docente

¿Puede existir una identidad sin iniciar sesión ni tener licencia? Sí: existencia, acceso y licenciamiento son estados distintos.

## Referencias

- [Crear usuario — Microsoft Graph](https://learn.microsoft.com/graph/api/user-post-users)


## Alternativa gráfica por paso

Abre el portal indicado con la identidad de laboratorio correspondiente. Las rutas son guías de navegación, no capturas de un tenant; los nombres pueden cambiar según idioma, licenciamiento, roles y despliegue del servicio. **Para cada escritura usa una sola modalidad.** Si la ruta por script conserva IDs, marcas o respaldos, no intercales cambios de la ruta visual sin reconciliar el estado; completa la limpieza con el mismo flujo. “Parcial” y “Simulación” no reproducen todos los efectos del comando; se indican sus límites.

### Paso 1 — Preparar SDK

- Ejecuta Setup -InstallMissing. Comprueba Connect-MgGraph, Get-MgUser y New-MgUser, sin cambios al tenant.

### Paso 2 — Consultar usuarios

- Ejecuta List para autenticar y listar usuarios. Alternativa de lectura: Entra ID → Usuarios → Todos los usuarios.

### Paso 3 — Validar archivo (Parcial)

- **Ruta:** Explorador / simulador local → Explorador → data/new-hires.csv → Editor de texto o Excel.
- **En pantalla:** Revisa alias y nombres; usa el comando para validación completa. Si deseas alta masiva vía Entra, descarga su propia plantilla desde Usuarios > Bulk create; este CSV no se sube tal cual.
- **Evidencia:** Cinco filas únicas; no incluir contraseñas en el repositorio.
- [Documentación oficial: Alta masiva y plantilla CSV](https://learn.microsoft.com/en-us/entra/identity/users/users-bulk-add).

### Paso 4 — Consultar directorio (Lectura)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Entra ID → Usuarios → Todos los usuarios → Buscar UPN.
- **En pantalla:** Busca cada uno de los cinco UPN exactos del CSV y comprueba si existen. No confundir nombre visible con identidad única.
- **Evidencia:** Inventario de faltantes y existentes.
- [Documentación oficial: Crear y administrar usuarios](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-create-delete-users).

### Paso 5 — Crear solo faltantes (Acción alternativa)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Entra ID → Usuarios → Nuevo usuario → Crear usuario.
- **En pantalla:** Por cada fila ausente, usa nombre y UPN del CSV, departamento AB650 Lab 3 y desmarca Account enabled para mantener la cuenta bloqueada. No asignes licencia ni roles. En Bulk create usa la plantilla oficial, no el CSV del demo; si no garantiza cuentas deshabilitadas, usa alta individual.
- **Evidencia:** Cada cuenta existe y permanece bloqueada, sin licencia.
- [Documentación oficial: Crear y administrar usuarios](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-create-delete-users).

### Paso 6 — Verificar por usuario (Lectura)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Entra ID → Usuarios → Cuenta de prueba → Información general y Propiedades.
- **En pantalla:** Revisa UPN, Object ID, estado de cuenta, departamento, roles y licencias; compara con CSV, anotando solo IDs localmente.
- **Evidencia:** Cinco cuentas previstas, sin acceso activo ni licenciamiento.
- [Documentación oficial: Crear y administrar usuarios](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-create-delete-users).
