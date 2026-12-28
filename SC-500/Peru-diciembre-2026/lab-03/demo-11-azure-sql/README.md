# SC-500 · Demo 11 — Proteger Azure SQL: Entra, auditoría y Private Endpoint

Clase 3 · 21 dic 2026 · duración estimada 55 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

**Aplicación a este demo:** El administrador Entra de SQL y usuarios de prueba deben ser del directorio asociado a Azure. No usar el administrador MCT por defecto.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una base con datos de IA necesita administrador grupal, trazabilidad y red privada.
- **Solución:** Habilitar auditoría y probar antes de aislar la base.
- **Analogía:** Primero instalar las cámaras, luego cerrar la puerta pública.
- **Arquitectura:** Grupo Entra → Azure SQL y auditoría → Private Endpoint / DNS → Log Analytics

![Arquitectura de práctica — Azure SQL: Entra, auditoría y Private Link](../../arquitecturas/demo-11.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-11.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permisos SQL y red; grupo Entra de laboratorio; región con cuota SQL. Crear SQL server con Entra-only si disponible, nunca guardar contraseña en script.

**Costo y alcance:** SQL, LAW y Private Endpoint facturables; Defender opcional. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-03\demo-11-azure-sql\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Abre una consola PowerShell 7 dedicada a Azure. Completa el inicio de sesión y comprueba el contexto antes de pegar los bloques:
```powershell
$tenantAzure = Read-Host 'Tenant ID de la suscripción Azure (GUID)'
$subscriptionAzure = Read-Host 'Subscription ID Azure actual (GUID)'
az login --tenant $tenantAzure
# Espera hasta terminar el selector y recuperar el prompt.
az account set --subscription $subscriptionAzure
& .\Test-DemoRequisitos.ps1 -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
$testUserAzure = Read-Host 'UPN usuario de prueba del directorio Azure (obligatorio para Demo 01, opcional en otros demos)'
```

## 1. Inspeccionar el entorno

**Qué y por qué:** Comprueba el contexto; no crea nada.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 11 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Preparar red y Log Analytics

**Qué y por qué:** Construir el entorno reproducible antes de crear el servidor.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 11 -Action Prepare -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → RG → VNet y Log Analytics.

**Resultado esperado:** VNet, subred de endpoints y workspace. Nombre SQL sugerido en salida.

## 3. Crear servidor y base de laboratorio

**Qué y por qué:** Elige región SQL disponible sin crear múltiples servidores parciales. Usar grupo de seguridad de prueba con miembro autorizado.

**Ruta gráfica:** Portal → SQL databases → Create → RG marcado; nuevo logical server con nombre sugerido, grupo Entra admin; SQL DB ai-workload-db con Basic o Serverless según disponibilidad/costo; permitir solo IP temporal en Networking, nunca Allow Azure services global.

**Resultado esperado:** Base Online, administrador Entra de grupo y autenticación Entra-only si disponible.

## 4. Habilitar auditoría ANTES de cerrar red

**Qué y por qué:** Configura SQL Auditing realmente, no solo una diagnostic setting.

**Ruta gráfica:** SQL server → Security → Auditing → On → Log Analytics → law-sc500-sql → Save. Verifica categoría y genera nueva consulta.

**Resultado esperado:** Auditing On, destino LAW, SQLSecurityAuditEvents habilitado.

## 5. Insertar evidencia SQL ficticia

**Qué y por qué:** Pega solamente SQL en Query Editor (no PowerShell ni $TSQL). Evita DROP de tabla existente.

**Ejecutar exclusivamente en SQL (Query Editor)**

```sql
IF OBJECT_ID(N'dbo.AiModelMetadata', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.AiModelMetadata (Id int PRIMARY KEY, ModelName nvarchar(100), Classification nvarchar(30));
  INSERT dbo.AiModelMetadata VALUES
    (1,N'Fraud-Detection-v3',N'Confidential'),
    (2,N'Support-Copilot',N'Internal'),
    (3,N'Demand-Forecast',N'Confidential');
END;
SELECT * FROM dbo.AiModelMetadata;
```

**Ruta gráfica:** SQL database → Query editor → login Entra; IP temporal autorizada.

**Resultado esperado:** Tres filas de ejemplo; SELECT ejecutado correctamente.

## 6. Crear Private Endpoint y DNS privado

**Qué y por qué:** Reutilizar zona, vínculo y endpoint si existen; esperar conexión Approved antes de aislar.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 11 -Action PrivateLink -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** SQL server → Networking → Private access → Create endpoint sqlServer; DNS privatelink.database.windows.net.

**Resultado esperado:** PE Approved, DNS zone group, VNet linked.

## 7. Cerrar acceso público y validar DNS

**Qué y por qué:** Primero comprobar Approved y resolución privada desde VNet; Query Editor desde Internet dejará de funcionar.

**Ruta gráfica:** SQL server → Networking → retirar regla temporal de instructor, Allow Azure services Off y Public network access Disabled. No afirmar conexión privada sin cliente de red.

**Resultado esperado:** Public network access Disabled; acceso privado probado desde cliente VNet, si está disponible.

## 8. Descubrir esquema KQL antes de filtrar

**Qué y por qué:** Evitar Failed to resolve scalar expression statement_s: comprobar tablas y columnas.

**Ejecutar exclusivamente en KQL**

```kusto
AzureDiagnostics
| where TimeGenerated > ago(24h)
| where Category == "SQLSecurityAuditEvents"
| take 10
```

**Ruta gráfica:** LAW → Logs → Last 24 hours. Si AzureDiagnostics no existe, verificar destino de auditoría y consultar tablas disponibles.

**Resultado esperado:** Eventos recientes, o esperar ingesta. No asumir que las columnas dinámicas existen.

## 9. Consultar sentencia con tolerancia a columnas

**Qué y por qué:** column_ifexists protege contra columnas aún inexistentes; si no hay filas, no es prueba de ausencia de actividad.

**Ejecutar exclusivamente en KQL**

```kusto
AzureDiagnostics
| where TimeGenerated > ago(24h)
| where Category == "SQLSecurityAuditEvents"
| extend StatementText=tostring(column_ifexists("statement_s","")), ServerName=tostring(column_ifexists("server_instance_name_s","")), DatabaseName=tostring(column_ifexists("database_name_s","")), AuditSucceeded=tostring(column_ifexists("succeeded_s","")), Principal=tostring(column_ifexists("server_principal_name_s",""))
| where StatementText contains "AiModelMetadata"
| project TimeGenerated, ServerName, DatabaseName, Principal, StatementText, AuditSucceeded
| order by TimeGenerated desc
```

**Ruta gráfica:** LAW → Logs; ejecutar tras generar evidencia y esperar.

**Resultado esperado:** Evento de AiModelMetadata, hora, usuario y resultado si datos disponibles.

## 10. Comprobar servidor y endpoint

**Qué y por qué:** Mostrar estado sin credenciales; Defender se revisa en portal, no se activa a nivel de suscripción automáticamente.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 11 -Action Validate -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** SQL → Networking, Microsoft Entra ID, Auditing y Defender for Cloud → Databases.

**Resultado esperado:** Base Online, acceso público Disabled, PE Approved.

## 11. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 11 -Action Cleanup -TenantId $tenantAzure -SubscriptionId $subscriptionAzure -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **Incorrect syntax near '$TSQL'**: Estás en Query Editor: pega solo T-SQL, no variables PowerShell.
- **statement_s no se resuelve**: Primero inspecciona filas y luego column_ifexists; verifica categoría y tabla.
- **SQL región no disponible**: Cambiar región en creación; limpiar recursos parciales antes de reintentar.
- **PE Pending / DNS pública**: Aprobar conexión, vincular zona privada y probar resolución desde VNet.
- **No hay auditoría**: Habilitar SQL Auditing antes de generar SELECT, ampliar ventana y esperar.

## Fuente oficial
- [Secure SQL Database (2B) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../clase-03-seguridad-datos/index.html#sql)
