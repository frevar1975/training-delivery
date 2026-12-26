# Demo 06.02 — Configuración de Copilot, extensibilidad y conectores

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**20 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
El área quiere buscar fuentes externas y contenido corporativo; una conexión no debe exponer archivos fuera de los permisos originales.

## Requisitos
Acceso al centro admin; Graph Authentication 2.41.2 solo para lectura opcional de un conector propio, permiso ExternalItem.Read.All amplio que requiere autorización específica. No conceder nuevo consentimiento, no crear conector, no activar proveedor ni ampliar políticas globales.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Mapear controles (READ)

Clasifica web search, Copilot Search, auto-compra, disclaimers, experiencias de imágenes/video, proveedores externos y SharePoint AI skills según riesgo. Lee valores y ámbito, no los cambies; identifica controles no disponibles por licencia/región.

**Ruta gráfica:** Microsoft 365 admin center → Copilot → Settings; Integrated apps; SharePoint admin center → Settings.

**Resultado esperado:** Matriz control, valor observado, ámbito y decisión; sin cambios.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## 2. Analizar ACL sintética (SIM)

Revisa el conector ficticio, usuarios y resultados previstos. Distingue ACL por grupo de ACL por usuario, y contenido indexado de permisos originales.

```powershell
& ".\lab-06\demo-02-configuracion-connectors\scripts\Inspect-ConnectorAcl.ps1" 
```

**Ruta gráfica:** Abrir ../data/connector-case.json.

**Resultado esperado:** Matriz permitidos/denegados explicada, no prueba autorización real.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## 3. Inspeccionar conexión real propia (READ)

Opcional: identifica Connection ID e Item ID de un único elemento de laboratorio ya indexado; requiere permiso de lectura ya aprobado. No conceder consentimiento nuevo. El script solicita READ y devuelve ACL sin contenido. Si no hay conector, seguir caso sintético.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 06.02
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-06\demo-02-configuracion-connectors\scripts\Inspect-ConnectorAcl.ps1" -Mode Read -Tenant $tenant -ConnectionId $connectionId -ItemId $itemId
```

**Ruta gráfica:** Microsoft 365 admin center → Copilot → Connectors → seleccionar conexión de prueba → propiedades, estado de ingesta; Graph GET /external/connections/{id}/items/{id}.

**Resultado esperado:** ACL y estado del elemento conocido, no se exporta contenido.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://learn.microsoft.com/graph/api/externalconnectors-externalitem-get)

## 4. Contrastar experiencia (PORTAL)

Con dos cuentas de prueba y un conector ya autorizado, formula la misma consulta de Copilot Search y verifica cita del elemento permitido; repite con el perfil fuera de ACL. Si ingesta está pendiente o feature no existe, resultado pendiente y demo local. No fuerces reindex, ni amplíes permisos.

**Ruta gráfica:** Copilot Search → consultar texto ficticio → abrir cita, desde ambos perfiles aislados.

**Resultado esperado:** Acceso real solo cuando se observó; diferencias se investigan.

[Portal](https://m365.cloud.microsoft/chat) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## Evaluación

**Pregunta:** ¿Conectar un repositorio convierte todos sus documentos en accesibles para todos?

**Respuesta:** No. Deben conservarse las ACL de origen y probar acceso efectivo; una conexión existente no demuestra indexación ni acceso.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)
