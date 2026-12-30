# EX-01 — Unidad administrativa de dispositivos (práctica de certificación)

**Tipo:** ejercicio original Sí/No + demo local y lectura opcional en Microsoft Entra. No es una reproducción de preguntas oficiales ni una certificación de resultado del tenant.

**Lab relacionado:** 03.04, unidades administrativas y Helpdesk. Momento: inmediatamente después de mostrar delegación administrativa (diapositiva por confirmar). Duración: 15–20 min.

**Tenant:** simulación sin tenant. Para la consulta o práctica visual real, TENANT ANTIGUO (AB-650), o TENANT COPILOT MCT (nuevo) solamente previa verificación y autorización. No usar TENANT AZURE.

## Ejercicio y validación

El área de soporte de una consultora requiere delegar administración de equipos registrados en Entra, de Windows o Android. No quiere incluir equipos unidos a Entra ni dispositivos de otros sistemas operativos.

Regla:

    (device.deviceTrustType -eq "Workplace") -and (device.deviceOSType -in ["Windows","Android"])

| Equipo sintético | trustType | operatingSystem |
|---|---|---|
| PC-LAB-A | AzureAD | Windows |
| PC-LAB-B | Workplace | Windows |
| MOBILE-LAB-A | Workplace | iOS |
| MOBILE-LAB-B | Workplace | Android |
| PC-LAB-C | ServerAD | Windows |
| MOBILE-LAB-C | Workplace | AndroidEnterprise |

Abre el simulador, marca Sí/No por equipo y verifica. Las respuestas esperadas son NO, SÍ, NO, SÍ, NO, NO. El último equipo no coincide con el literal exacto Android; no generalizar sistemas operativos a partir del nombre comercial. Intune y el registro en Entra son propiedades diferentes. No se incluye una condición de gestión MDM.

## PowerShell (7+)

Desde la raíz del curso en una consola nueva:

    Set-Location .\exam\case-01-au
    .\scripts\Test-ExamAU.ps1

No requiere Graph ni licencias en modo Practice. Si se dispone de un tenant autorizado, comprueba en el centro Entra la cuenta y Tenant ID. Opcionalmente copia el Object ID de una AU existente que estés autorizado a inspeccionar.

    $tenantId = Read-Host 'Tenant ID de Entra autorizado'
    $account = Read-Host 'UPN exacto de tu cuenta autorizada'
    .\scripts\Test-ExamAU.ps1 -Mode Tenant -TenantId $tenantId -ExpectedAccount $account

Para verificar una AU existente:

    $auId = Read-Host 'Object ID de la AU de laboratorio'
    .\scripts\Test-ExamAU.ps1 -Mode Tenant -TenantId $tenantId -ExpectedAccount $account -AdministrativeUnitId $auId

La consulta usa Microsoft.Graph.Authentication, Device.Read.All y, si se especifica una AU, AdministrativeUnit.Read.All; consentimiento y rol de lectura admitido deben existir. No conceder permisos a terceros, no exportar ni publicar inventario. El script verifica contexto y cierra su sesión. No escribe datos en Graph. Una AU con regla distinta puede tener resultados distintos.

## Ruta gráfica real opcional

1. Entra al centro de administración Microsoft Entra: Identity > Devices > All devices. Verifica SO y Join type de equipos autorizados.
2. Identity > Roles & admins > Administrative units. Inspecciona una AU dedicada si existe. Para crear otra, solo con autorización y Privileged Role Administrator o rol personalizado pertinente, crea una unidad llamada AB650-EX01-AU (nombre único y exclusivo de laboratorio). No reutilices ni modifiques una AU de otro instructor.
3. Abre Properties, Membership type = Dynamic Device, Add dynamic query, introduce la regla del ejercicio y guarda. La regla puede incluir objetos existentes del tenant; no asignes roles administrativos a la AU.
4. Consulta Devices/Members y espera procesamiento dinámico. No declares fallo por una lista temporalmente vacía. Si no hay dispositivos elegibles, valida el criterio con el simulador; no inventes equipos registrados.
5. Compara los atributos con la membresía observada. Si creaste la AU durante esta práctica y está autorizada para eliminación, verifica nombre e ID y elimina únicamente esa AU vacía de asignaciones de rol. No elimines dispositivos.

Si hay 403, comprueba el consentimiento, el rol y el tenant. Si falta la opción Dynamic Device, verifica rol, tipo de AU, interfaz y capacidad/licencia. Si no hay equipos, usa la simulación. No se requieren recursos Azure para esta práctica.

Fuentes técnicas:
- https://learn.microsoft.com/entra/identity/role-based-access-control/admin-units-members-dynamic
- https://learn.microsoft.com/entra/identity/users/groups-dynamic-membership
- https://learn.microsoft.com/graph/api/administrativeunit-list-members
- https://learn.microsoft.com/graph/api/device-list

**Estado:** preparado; simulación web verificable localmente, lectura Graph y ruta gráfica pendientes de prueba en un tenant autorizado.
