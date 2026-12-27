# Demo 03.2 — Grupos de seguridad y errores

## Paso 0 — Ubicación y comprobación previa (obligatorio)

**Carpeta relativa a la raíz del curso:** `lab-03\demo-02-grupos-errores`. No importa en qué carpeta se instaló el repositorio; no copies rutas de otra máquina. Abre Windows PowerShell 5.1 con `powershell.exe -NoProfile` (salvo que el demo indique otra versión). Ejecuta el siguiente bloque completo desde cualquier carpeta. Escribe la ruta absoluta de la raíz del curso (Enter usa la predeterminada). Si falta, se crea; los scripts y datos faltantes se descargan sin reemplazar archivos locales. Alternativamente, desde el panel local, usa **Ver preparación completa**; detecta la raíz y los botones de los pasos incluyen descarga y comprobación.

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
$ab650Folder = Join-Path $ab650Root 'lab-03\demo-02-grupos-errores'
Set-Location -LiteralPath $ab650Folder -ErrorAction Stop
Get-Location
foreach ($ab650Module in @('Microsoft.Graph.Authentication')) {
    if (!(Get-Module -ListAvailable -Name $ab650Module)) { Write-Warning "Modulo faltante: $ab650Module. Revisa los requisitos antes de continuar." }
}
}
```

Si aparece un módulo faltante, instálalo solo con autorización: `Install-Module -Name <nombre> -Scope CurrentUser -Repository PSGallery` (sustituye el marcador por el nombre). No cambies globalmente la política de ejecución ni ignores errores. Si hay conflicto de ensamblados, usa una ventana limpia por servicio y repite Paso 0. Después de comprobar la ubicación, los scripts se ejecutan con `.\scripts\...` desde esta carpeta. Todas las variables y funciones de pasos previos deben permanecer en la misma sesión; al cambiar de ventana repite los pasos de conexión e inicialización. Confirma siempre la identidad y tenant antes de aplicar. Los archivos de estado y configuraciones locales no deben publicarse.

**Prerrequisito específico:** Completa Demo 03.1 antes. El CSV contiene el conjunto autorizado; no borres cuentas existentes al limpiar la prueba temporal.


Membresías de prueba, lote con UPN duplicado y limpieza segura del usuario temporal.

## Abrir guía

Desde la carpeta de este demo (realiza Paso 0): `Start-Process .\index.html`.

O desde la carpeta del demo: `Start-Process .\index.html`.

Introduce el dominio real en el índice o en la página. No utilices el marcador de ejemplo. Los botones de copia preparan la carpeta automáticamente. No ingreses credenciales en la página.

## PowerShell

Requisitos: tenant de práctica autorizado, Windows PowerShell 5.1, módulo Microsoft.Graph.Authentication para Graph. Si hay conflictos de autenticación/ensamblados, abre una sesión con `powershell.exe -NoProfile`. Inspecciona el script antes de ejecutarlo.

Desde la carpeta del demo, ejecuta cada modo por separado. Los modos de escritura requieren `-Apply` y confirmación explícita. Sustituye los marcadores locales:

```powershell
$tenant = Read-Host 'Dominio real .onmicrosoft.com'
& '.\scripts\Invoke-GroupsDemo.ps1' -Tenant $tenant -Mode Group -Apply
& '.\scripts\Invoke-GroupsDemo.ps1' -Tenant $tenant -Mode Members -Apply
& '.\scripts\Invoke-GroupsDemo.ps1' -Tenant $tenant -Mode Verify
& '.\scripts\Invoke-GroupsDemo.ps1' -Tenant $tenant -Mode Negative -Apply
& '.\scripts\Invoke-GroupsDemo.ps1' -Tenant $tenant -Mode Cleanup -Apply -RunFile 'RUTA-JSON-LOCAL'
```

Las rutas mostradas ya corresponden a la carpeta del demo.

Para Cleanup utiliza únicamente la ruta JSON local generada por Negative cuando fue interrumpido. No publiques ese registro. El modo Negative genera un alias temporal nuevo y solicita eliminar sólo su identidad; si la creación no fue confirmada, verifica primero por UPN. No borra permanentemente elementos de la papelera.

## Evidencia y límites

Probados el grupo y sus membresías, un lote con error y éxito, la eliminación del usuario temporal y la conservación de las identidades originales. Esta versión consolidada aún no se ha ejecutado de extremo a extremo.

## Explicación docente

¿Por qué una fila incorrecta no impide procesar la siguiente? El try/catch se aplica a cada solicitud individual.

## Referencias

- [Crear grupo — Microsoft Graph](https://learn.microsoft.com/graph/api/group-post-groups)
- [Eliminar usuario — Microsoft Graph](https://learn.microsoft.com/graph/api/user-delete)


## Alternativa gráfica por paso

Abre el portal indicado con la identidad de laboratorio correspondiente. Las rutas son guías de navegación, no capturas de un tenant; los nombres pueden cambiar según idioma, licenciamiento, roles y despliegue del servicio. **Para cada escritura usa una sola modalidad.** Si la ruta por script conserva IDs, marcas o respaldos, no intercales cambios de la ruta visual sin reconciliar el estado; completa la limpieza con el mismo flujo. “Parcial” y “Simulación” no reproducen todos los efectos del comando; se indican sus límites.

### Paso 1 — Crear grupo (Acción alternativa)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Entra ID → Grupos → Todos los grupos → Nuevo grupo.
- **En pantalla:** Selecciona Seguridad, membresía asignada, nombre AB650-L3-Regional-Operations-New-Hires y descripción del script; reutiliza si coincide. No habilites asignación a roles.
- **Evidencia:** Grupo de seguridad único, no habilitado para correo.
- [Documentación oficial: Administrar grupos](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-manage-groups).

### Paso 2 — Agregar miembros (Acción alternativa)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Grupos → AB650-L3-Regional-Operations-New-Hires → Miembros → Agregar miembros.
- **En pantalla:** Selecciona solo las cinco cuentas del CSV de Lab 3. Evita coincidencias por nombre sin verificar UPN.
- **Evidencia:** Cinco integrantes previstos.
- [Documentación oficial: Administrar grupos](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-manage-groups).

### Paso 3 — Comprobar membresía (Lectura)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Grupos → Grupo de prueba → Miembros.
- **En pantalla:** Revisa lista y número de miembros, abre cada cuenta si es necesario para verificar Object ID. No modificar otros grupos.
- **Evidencia:** Los cinco UPN de práctica pertenecen al grupo.
- [Documentación oficial: Administrar grupos](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-manage-groups).

### Paso 4 — Demostrar UPN duplicado (Parcial)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Usuarios → Nuevo usuario → Crear usuario.
- **En pantalla:** La UI permite intentar validar el UPN de Priya ya existente; no lo modifiques. Detente ante el rechazo. El ensayo de lote con una fila fallida y otra creada de forma independiente, junto con su registro local, requiere el script.
- **Evidencia:** Conflicto identificado; no afirmar equivalencia completa con la API.
- [Documentación oficial: Crear y administrar usuarios](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-create-delete-users).

### Paso 5 — Limpiar usuario temporal (Parcial)

- **Ruta:** [Microsoft Entra admin center](https://entra.microsoft.com/) → Usuarios → Todos los usuarios → Usuario temporal identificado.
- **En pantalla:** Consulta el JSON local del ciclo para confirmar ID exacto y departamento AB650 Lab 3 Negative Test; si usaste PowerShell, sigue su limpieza. Si hiciste un ensayo visual autorizado, elimina solo ese objeto temporal tras confirmar su ID. Nunca borres las cinco cuentas originales.
- **Evidencia:** Objeto temporal retirado; los cinco usuarios originales conservados.
- [Documentación oficial: Crear y administrar usuarios](https://learn.microsoft.com/en-us/entra/fundamentals/how-to-create-delete-users).
