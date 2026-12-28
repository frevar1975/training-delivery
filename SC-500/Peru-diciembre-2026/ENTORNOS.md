# SC-500 Perú — Arquitectura de entornos

## Decisión operativa

| Perfil | Usar | No usar |
|---|---|---|
| NUEVO MCT (6 demos + Lab 00) | Beneficio Copilot for MCTs: E5, Copilot y usuarios existentes. Graph delegado, Entra, M365, Purview, XDR y Copilot Studio. Mantener el entorno Power Platform ya disponible. | Suscripción Azure, credenciales del tenant anterior, cuentas de emergencia como test, capacidad de pago. |
| AZURE ACTUAL (16 demos) | Suscripción de laboratorio autorizada y su directorio asociado. Azure CLI, ARM/portal y servicios Azure; permisos, costo y cuota por demo. | IDs o UPN MCT como sustitutos; no mover la suscripción. |
| ANTERIOR AB-650 | Conservar laboratorios y configuraciones existentes. Si resulta ser el directorio de la suscripción Azure autorizada, las operaciones ARM de SC-500 siguen limitadas a esa suscripción. | Demos de M365 de SC-500 en este tenant; migraciones o cambios globales. |

No guardar Tenant IDs, UPNs, subscription IDs ni datos reales en Git. El índice guarda los perfiles localmente en el navegador, presenta el Tenant/UPN configurado y aplica el perfil fijo de la demo; guardar no verifica autenticación. Comprueba directorio/cuenta en portal antes de un cambio manual. Los comandos validan la sesión al ejecutarlos.

## Selección local de tenant

Usa [PERFILES.md](PERFILES.md) para guardar los dos tenants fuera del repositorio. El selector de identidad permite consultar el tenant anterior expresamente; para las operaciones y rutas manuales de los demos M365 vuelve a TENANT COPILOT. Azure permanece independiente de esta selección. El índice muestra IDs enmascarados y los comandos usan los valores del archivo en PowerShell.

## Demos de IA: Copilot vs. Azure

Consulta la [revalidación de tecnología, licencias y prerrequisitos](IA-ENTORNOS.md). La IA empresarial de M365 (13, 20, 22) aprovecha TENANT COPILOT; Foundry/Gateway, Defender for AI, CSPM y Sentinel conservan la suscripción Azure. El lab oficial Agent ID también contempla Foundry y exige una suscripción autorizada para esa preparación; es una diferencia con la adaptación MCT. Security Copilot depende de capacidad incluida efectivamente habilitada.

## Matriz de demos

| Demo | Perfil obligatorio | Escenario |
|---|---|---|
| [01 — Azure RBAC y mínimo privilegio](lab-01/demo-01-azure-rbac/index.html) | Suscripción Azure actual | El usuario Reader/Contributor debe pertenecer o estar autorizado en el directorio de la suscripción Azure, no al MCT por defecto. |
| [02 — Managed Identity + Key Vault](lab-01/demo-02-managed-identity/index.html) | Suscripción Azure actual | Identidad administrada y Key Vault en la misma suscripción de Azure; no crear la identidad en el MCT. |
| [03 — Conditional Access y What If](lab-01/demo-03-conditional-access/index.html) | Nuevo tenant MCT | Crear SC500-PE-MFA en modo Report-only, incluir solo usuario principal de prueba MCT, excluir administrador y cuentas de emergencia; usuario de comparación fuera del alcance. Target: Office 365. No cambiar la política existente. |
| [04 — App Registration y JWT](lab-01/demo-04-app-registration-jwt/index.html) | Nuevo tenant MCT | Registrar app single-tenant en el nuevo MCT; usar su Tenant ID y Client ID de esa app en Python, nunca los de Azure/AB-650. |
| [05 — Guardar y recuperar un secreto](lab-02/demo-05-key-vault/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [06 — Key Vault con identidad administrada: 403 → 200](lab-02/demo-06-key-vault-managed-identity/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [07 — Soft Delete y Purge Protection](lab-02/demo-07-key-vault-soft-delete/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [08 — Azure Policy: Audit frente a Deny](lab-02/demo-08-azure-policy-audit-deny/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [09 — Resource Locks: CanNotDelete / ReadOnly](lab-02/demo-09-resource-locks/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [10 — Proteger Azure Storage: SAS, firewall y Defender](lab-03/demo-10-azure-storage/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [11 — Proteger Azure SQL: Entra, auditoría y Private Endpoint](lab-03/demo-11-azure-sql/index.html) | Suscripción Azure actual | El administrador Entra de SQL y usuarios de prueba deben ser del directorio asociado a Azure. No usar el administrador MCT por defecto. |
| [12 — Red: hub-spoke, ASG, NSG, Private Link y Network Watcher](lab-04/demo-12-network-security/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [13 — Identificar riesgos de datos para IA con Purview](lab-05/demo-13-purview-dspm/index.html) | Nuevo tenant MCT | SharePoint, Purview, etiquetas, DLP y Microsoft 365 Copilot se investigan en el MCT; usa dos usuarios existentes con licencias y datos sintéticos. No crear entornos Power Platform. |
| [14 — Privileged Identity Management: acceso Just-in-Time](lab-01/demo-14-pim/index.html) | Nuevo tenant MCT | PIM para roles de directorio Entra en el MCT (no PIM de recursos Azure). Antes de asignar, comprobar roles directos e indirectos del usuario. |
| [15 — AI Gateway y seguridad de Foundry](lab-06/demo-15-foundry-ai-gateway/index.html) | Suscripción Azure actual | Foundry, APIM y sus identidades pertenecen a Azure; Microsoft 365 Copilot del MCT no sustituye cuota/modelos/capacidad Foundry. |
| [16 — Monitorear seguridad de IA con Defender for Cloud](lab-06/demo-16-defender-ai/index.html) | Suscripción Azure actual | Defender for Cloud en Azure no equivale a Defender XDR del MCT; revisar planes y costo en la suscripción. |
| [17 — AKS, ACR y Defender for Containers](lab-06/demo-17-aks-containers/index.html) | Suscripción Azure actual | Recursos, permisos, costos y directorio de la suscripción Azure autorizada. |
| [18 — App Services, WAF y API Management](lab-07/demo-18-appservice-apim/index.html) | Suscripción Azure actual | App Service Authentication y registro de aplicación de este backend deben usar el directorio de la suscripción Azure; no reutilizar el registro de Demo 04 del MCT. |
| [19 — Defender CSPM: postura, cumplimiento y rutas de ataque](lab-07/demo-19-defender-cspm/index.html) | Suscripción Azure actual | Defender CSPM es un plan de Azure, no una licencia M365 E5. No habilitar planes de pago sin autorización. |
| [20 — Seguridad de identidades de agente con Entra y Defender XDR](lab-07/demo-20-entra-agent-id/index.html) | Nuevo tenant MCT | Agent ID, Defender XDR y Copilot Studio se comprueban en el nuevo MCT; reutilizar su entorno existente. Si la licencia/función no está disponible, solo análisis. |
| [21 — Microsoft Sentinel: recolección y automatización](lab-08/demo-21-sentinel/index.html) | Suscripción Azure actual | Sentinel y Azure Activity se mantienen en Azure. No conectar Defender XDR del MCT a un workspace Azure de otro directorio ni reenviar datos entre tenants; solo conectar fuentes autorizadas compatibles del mismo contexto. |
| [22 — Microsoft Security Copilot: investigación con evidencia](lab-08/demo-22-security-copilot/index.html) | Nuevo tenant MCT | Security Copilot en el nuevo MCT solo si hay acceso/capacidad incluida y datos de ese tenant. No asumir acceso a Sentinel de la suscripción Azure ni vincular datos entre directorios. No contratar SCU. |

## Inicio local (PowerShell 7)

Abre el índice desde la carpeta del curso con `./Start-SC500.cmd`. Configura Nuevo MCT y Azure actual de manera separada; no copies un Tenant ID de un perfil al otro. Usa el perfil separado del navegador para cada entorno, con ventanas InPrivate distintas para las cuentas de prueba; comprueba la cuenta activa.

**PowerShell 7:** los bloques dinámicos del índice detectan Windows PowerShell 5.1. Si es necesario, abren `pwsh.exe` con `-NoExit` y ejecutan el paso, dejando la nueva sesión abierta. Si ya estás en PowerShell 7, ejecutan el paso en esa misma sesión para conservar Graph. Si el comando no se encuentra, instala o abre PowerShell 7. Los comandos manuales del README requieren abrir `pwsh -NoProfile` primero y comprobar `$PSVersionTable.PSVersion`.

### Consola MCT (sin Azure CLI)

```powershell
pwsh -NoProfile
# Ejecuta lo siguiente DENTRO de la nueva consola PowerShell 7
$tenantMct = Read-Host 'Tenant ID del beneficio MCT'
$adminMct = Read-Host 'UPN administrador MCT'
$testUserMct = Read-Host 'UPN de prueba MCT'
$comparisonUserMct = Read-Host 'UPN de comparación MCT'
foreach ($userMct in @($testUserMct,$comparisonUserMct)) {
  .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct -TestUser $userMct
}
.\Invoke-SC500MCT.ps1 -Demo '03' -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
```

Validar licencias por usuario y roles directos/heredados. No inferir PIM, DSPM, Agent ID o capacidad Security Copilot por el SKU. No reutilizar tenant expirado, contratar capacidad ni crear entornos de Power Platform. Reconfigurar el perfil si caduca.

### Consola Azure (separada)

Descubre **primero** el directorio asociado a tu suscripción en el portal Azure → Subscriptions; no asumas que sea el tenant anterior. En PowerShell 7, en la carpeta del curso:

```powershell
$tenantAzure = Read-Host 'Tenant ID asociado a la suscripción Azure'
$subscriptionAzure = Read-Host 'Subscription ID Azure autorizada'
az login --tenant $tenantAzure
# Espera volver al prompt. Después:
az account set --subscription $subscriptionAzure
.\Test-DemoRequisitos.ps1 -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

Confirma Tenant ID, Subscription ID y cuenta devueltos. El usuario de prueba Azure se elige dentro del directorio de la suscripción, no se copia desde MCT. Los demos Azure que usan Entra (RBAC, SQL, App Service) trabajan con identidad del directorio de Azure; no reutilizar la app de Demo 04. El ejecutor Azure rechaza los seis demos MCT.

## Límites y evidencia
- La política CA de Demo 03 se limita a un usuario MCT, Office 365, Report-only, sin tocar políticas existentes. Comparar una segunda cuenta fuera del alcance.
- Sentinel (21) y Defender for Cloud son Azure; Defender XDR (20/22) es MCT. No conectar automáticamente XDR de un tenant con Sentinel de otro ni asumir que Security Copilot pueda leer ambos.
- No copiar credenciales, documentos reales ni tokens; registra solo evidencia saneada. Verificar costos, capacidad y licencia en el contexto correcto. El material histórico no es la ruta operativa.
