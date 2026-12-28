# Lab 00 — Preparar tenant Copilot for MCTs (SC-500 Perú)

20–30 minutos de preparación independiente. No inicia sesión en Azure CLI ni necesita Subscription ID. No asigna licencias, crea usuarios ni otros entornos de Power Platform, ni compra capacidad.

**Perfil obligatorio: TENANT COPILOT MCT (nuevo).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

[Matriz de entornos](../ENTORNOS.md). Valida ambos usuarios existentes; no crees nuevos ni reasignes licencias para forzar resultados.

## Arquitectura de práctica

![Arquitectura de práctica — Preparación del beneficio MCT](../arquitecturas/demo-00.svg)

[Ampliar o descargar SVG](../arquitecturas/demo-00.svg) · [Galería de arquitecturas](../arquitecturas.html).

## Abrir
```powershell
cd C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Start-SC500.cmd
```

**PowerShell 7:** los bloques dinámicos del índice detectan Windows PowerShell 5.1. Si es necesario, abren `pwsh.exe` con `-NoExit` y ejecutan el paso, dejando la nueva sesión abierta. Si ya estás en PowerShell 7, ejecutan el paso en esa misma sesión para conservar Graph. Si el comando no se encuentra, instala o abre PowerShell 7. Los comandos manuales del README requieren abrir `pwsh -NoProfile` primero y comprobar `$PSVersionTable.PSVersion`.

## Perfiles del equipo

[Configura los tres tenants una sola vez](../PERFILES.md). Al abrir con Start-SC500.cmd, el selector muestra los perfiles y los GUID enmascarados. Los comandos de Validar tenant e Inspect leen el archivo; TENANT ANTIGUO (AB-650) está disponible en un bloque de consulta independiente. Los pasos prácticos usan TENANT COPILOT MCT automáticamente.

## Verificar el tenant
1. En Entra Overview, copia Tenant ID (GUID), dominio y cuenta administrativa autorizada. Comprueba vencimiento real del beneficio MCT en el correo y portal de administración; no infieras una fecha.
2. En una consola PowerShell 7 dedicada al MCT, comprueba el módulo. Instálalo manualmente solo si falta y aceptas el origen.
```powershell
Get-Module -ListAvailable Microsoft.Graph.Authentication
# Si falta, comando opcional:
# Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
```
3. Ejecuta el validador.
```powershell
$sc500Tenant = & .\Get-SC500LocalProfile.ps1 -Profile copilot
$tenantMct = $sc500Tenant.tenantId
$adminMct = $sc500Tenant.admin
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct
```

Para verificar licencias de un usuario test existente (no administrador, no emergencia), usa:
```powershell
$testUserMct = $sc500Tenant.testUser
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct -TestUser $testUserMct -AllServicePlans
```
El script comprueba TenantId, cuenta, tipo de autenticación y contexto Process, solicita LicenseAssignment.Read.All y muestra SKU, licencias habilitadas/asignadas y planes. Si falla la autenticación interactiva WAM, puedes usar -UseDeviceCode solo si CA y política del tenant lo permiten; de lo contrario usa el portal. No deshabilitar CA ni aceptar permisos de escritura. El consentimiento inicial a un ámbito de lectura se debe revisar antes de aceptarlo.

4. Verifica manualmente disponibilidad y acceso (no se deducen de los SKU):
- Entra: P1/P2, CA y PIM, roles efectivos del usuario test.
- M365 Admin: licencias asignadas y vencimiento.
- Purview: acceso a DSPM para IA, DLP y etiquetas; señales sujetas a licencia y procesamiento.
- Defender: XDR, datos de prueba disponibles.
- Copilot Studio: reutilizar entorno actual del beneficio; no crear entornos adicionales.
- Agent ID: CA para agentes requiere Agent 365 con licencia base elegible o E7; E5 + Copilot no equivale a Agent 365.
- Security Copilot: workspace y capacidad incluida si habilitada. La elegibilidad comercial E5/E7 no garantiza inclusión de un tenant temporal ni SCU. No aprovisionar capacidad pagada.
5. Usa el índice para configurar los tres perfiles independientemente. El perfil MCT usa Graph y los demos 03,04,13,14,20,22. El perfil Azure usa suscripción y CLI en los otros 16 demos.
6. Cierra Graph cuando termines: `Disconnect-MgGraph`.

## Corrección de errores

| Síntoma | Corrección |
| --- | --- |
| Connect-MgGraph no se reconoce | Verificar módulo Microsoft.Graph.Authentication y PowerShell 7. |
| Tenant o cuenta no coincide | Seleccionar cuenta MCT autorizada; el script detiene las consultas y desconecta contexto no coincidente. |
| Consent required / 403 | Confirmar ámbito de lectura, rol y licencia; usar portal con autorización. No conceder roles amplios. |
| WAM requiere interacción | Reautenticar en consola limpia; Device Code solo si la política permite el flujo. |
| Graph no muestra SKU o P2 | Comprobar Billing y nombre/estado de plan; no inferir disponibilidad. |
| Purview / Agent ID / Security Copilot no aparecen | Validar licencias, despliegue, rol y entorno; documentar limitación, no comprar capacidad. |
| Usuario test no licenciado | Usar usuario de prueba autorizado, independiente; no asignar licencias automáticamente. |

## Fuentes oficiales

- [Licenciamiento Entra](https://learn.microsoft.com/en-us/entra/fundamentals/licensing)
- [DSPM para IA](https://learn.microsoft.com/en-us/purview/ai-microsoft-purview-considerations)
- [Security Copilot incluido](https://learn.microsoft.com/en-us/copilot/security/security-copilot-inclusion)
- [Graph subscribedSkus](https://learn.microsoft.com/en-us/graph/api/subscribedsku-list)
- [Graph PowerShell Authentication](https://learn.microsoft.com/en-us/powershell/microsoftgraph/authentication-commands)

Registra localmente evidencia del tenant, licencias, roles directos, roles heredados y acceso real al portal. Una inspección correcta no certifica toda la función.
