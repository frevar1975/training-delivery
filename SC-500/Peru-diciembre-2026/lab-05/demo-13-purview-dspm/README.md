# SC-500 · Demo 13 — Identificar riesgos de datos para IA con Purview

Clase 5 · 4 ene 2027 · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** SharePoint, Purview, etiquetas, DLP y Microsoft 365 Copilot se investigan en el MCT; usa dos usuarios existentes con licencias y datos sintéticos. No crear entornos Power Platform.

[Matriz de entornos y configuración](../../ENTORNOS.md) · [Revalidación IA](../../IA-ENTORNOS.md).

## Problema → solución
- **Problema:** Copilot puede amplificar acceso excesivo que ya existe.
- **Solución:** Inspeccionar permisos, sensibilidad e interacciones; asignar responsables y remediar.
- **Analogía:** Una IA puede encontrar archivos que el lector ya tiene permiso para abrir.
- **Arquitectura:** Sitio SharePoint de prueba → Permisos excesivos controlados → Purview DSPM para IA → Remediación y reevaluación

![Arquitectura de práctica — Purview DSPM para IA: exposición de datos](../../arquitecturas/demo-13.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-13.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
**Revalidación de IA:** para registrar interacciones de Microsoft 365 Copilot, verifica licencia asignada al usuario, auditoría habilitada y permisos Purview. [Requisitos oficiales DSPM](https://learn.microsoft.com/en-us/purview/ai-microsoft-purview-considerations). No basta con comprobar un SKU a nivel de tenant.

Tenant M365 dedicado, SharePoint y Purview con licencias apropiadas, usuarios test, Copilot si se desea generar señales reales. No usar datos personales reales ni Everyone except external users en producción.

**Costo y alcance:** Licencias M365/Purview/Copilot; sin recursos Azure. Solo tenant MCT de laboratorio; no requiere suscripción Azure. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-05\demo-13-purview-dspm\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Completa el [Lab 00](../../lab-00/index.html) y usa la cuenta administrativa del beneficio MCT. No se requiere Azure CLI ni suscripción. Los permisos que solicita Graph son de lectura; si tu tenant pide consentimiento, revísalo y acéptalo solo si está autorizado.

```powershell
$tenantMct = Read-Host 'Tenant ID MCT (GUID)'
$adminMct = Read-Host 'UPN de la cuenta MCT'
$testUserMct = Read-Host 'UPN de usuario de prueba MCT distinto al admin (si corresponde)'
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Perfil MCT:** Reutiliza el entorno Copilot Studio existente. Crear solo un sitio/caso sintético de práctica si está permitido; nada de datos reales.


## 1. Comprobar identidad de directorio

**Qué y por qué:** Solo lectura; verifica que la cuenta y tenant son los correctos.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 13 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Ruta gráfica:** Entra → Overview y Microsoft 365 admin center → Billing → Licenses.

**Resultado esperado:** Tenant y usuario coinciden; licencias se revisan en portal.

## 2. Preparar SharePoint con datos ficticios

**Qué y por qué:** Crear sitio de comunicación privado SC500-AI-DataStore-PE con dos personas/grupos test y subir los archivos sintéticos incluidos; no usar datos reales ni compartir con toda organización.

**Ruta gráfica:** SharePoint admin center → Active sites → Create; site → Settings → Site permissions → grupo de prueba limitado; Documents → Upload archivos de data/lab-13. Anotar usuarios y permisos iniciales.

**Resultado esperado:** Finanzas autorizado; grupo de prueba adicional con Read solo para demostrar oversharing controlado.

## 3. Validar exposición y etiquetas

**Qué y por qué:** InPrivate como el usuario test no autorizado por la política de negocio; revisar si lee archivo ficticio.

**Ruta gráfica:** SharePoint → archivo → Manage access; Purview → Information Protection / Data Explorer, según licencia.

**Resultado esperado:** Acceso permitido por SharePoint aunque sea excesivo; documento sin etiqueta confirmado en Purview si señales disponibles.

## 4. DSPM para IA y actividad Copilot

**Qué y por qué:** Usar dashboard disponible (clásico o actual), revisar sitios con oversharing, archivos sensibles sin etiqueta e interacciones. No inventar alertas.

**Ruta gráfica:** Purview → Solutions → DSPM for AI → Overview / Recommendations; si existe licencia Copilot, pide a usuario test una consulta benigna a documento ficticio y revisa actividad autorizada.

**Resultado esperado:** Tres categorías evaluadas, si no hay telemetría anotar pendiente; señales pueden tardar 24–48 h o más.

## 5. Remediar y reevaluar

**Qué y por qué:** Retirar solo permiso adicional del grupo test, etiquetar documento y asignar responsable de seguimiento.

**Ruta gráfica:** SharePoint → Manage access → quitar permiso excesivo; Purview → Information Protection → aplicar etiqueta aprobada; revisa recomendaciones tras procesar señales.

**Resultado esperado:** El usuario test ya no puede leer, la etiqueta se aplica si disponible y se registra estado de re-evaluación.

## 6. Restaurar entorno

**Qué y por qué:** Retira acceso de prueba y elimina únicamente datos y sitio construidos para la demo; no borres sitio preaprovisionado del proveedor.

**Ruta gráfica:** SharePoint admin center → Active sites → sitio exacto → Delete solo si fue creado para esta demo.

**Resultado esperado:** Permisos iniciales y sitio/documentos de práctica retirados según autorización.

## Errores y corrección

- **PnP requiere ClientId**: Usar aplicación registrada autorizada explícitamente o portal; no reutilizar ClientId de otro tenant.
- **No aparece DSPM**: Verificar licencias, roles, experiencia actual y señales de prueba; no asumir cobertura.
- **No hay evento de Copilot**: Ingestión o licencia; mostrar evidencia de permisos separada de actividad.

## Fuente oficial
- [Identify AI Data Risks with Microsoft Purview – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../clase-03-seguridad-datos/index.html#purview)

## Archivos sintéticos
- [Employee_Salary_Report_2026.txt](../../data/lab-13/Employee_Salary_Report_2026.txt)
- [Q2_Financial_Statement_2026.txt](../../data/lab-13/Q2_Financial_Statement_2026.txt)
- [HR_Benefits_Guide_2026.txt](../../data/lab-13/HR_Benefits_Guide_2026.txt)

## Alternativa PnP (sin suscripción de Azure)
Crea el sitio **SC500 AI Data Store PE** en la URL exacta /sites/SC500-AI-DataStore-PE. Usa una app PnP propia autorizada del nuevo MCT. Confirma el dominio real de SharePoint desde el centro de administración del nuevo MCT antes de introducir la URL; el script exige ese host exacto y tú debes seleccionar la cuenta MCT en el login. Si no puedes comprobar estas condiciones, usa el portal. No uses el ID de otra organización.

```powershell
$mctSharePointHost = Read-Host 'Host SharePoint verificado del NUEVO MCT (sin https://)'
$site = Read-Host 'URL HTTPS exacta del sitio MCT'
$clientId = Read-Host 'Client ID PnP aprobado'
& .\lab-05\demo-13-purview-dspm\scripts\Invoke-PurviewSite.ps1 -SiteUrl $site -ExpectedMctHost $mctSharePointHost -ClientId $clientId -Action Inspect
& .\lab-05\demo-13-purview-dspm\scripts\Invoke-PurviewSite.ps1 -SiteUrl $site -ExpectedMctHost $mctSharePointHost -ClientId $clientId -Action Seed -Apply
& .\lab-05\demo-13-purview-dspm\scripts\Invoke-PurviewSite.ps1 -SiteUrl $site -ExpectedMctHost $mctSharePointHost -ClientId $clientId -Action Validate
```
Si la biblioteca no usa la ruta Shared Documents, comprueba su URL en SharePoint y usa la carga manual del portal. Para permisos excesivos, usa exclusivamente el grupo reducido de prueba y restáuralo al terminar.
