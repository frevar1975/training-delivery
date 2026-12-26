# Demo 05.01 — Purview: clasificación y etiquetas de sensibilidad

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**20 minutos · Híbrido.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
Finanzas necesita clasificar referencias internas y proteger documentos sin compartirlos con toda la organización.

## Requisitos
Purview Information Protection y roles de clasificación/etiquetado; dos cuentas de laboratorio no administradoras y grupo de seguridad habilitado para correo. Windows PowerShell 5.1 x64; EXO 3.11.1 para lectura. Las licencias y capacidades del tenant se verifican antes de crear.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Probar patrón local (SIM)

Ejecuta las muestras positivas y casi coincidentes. La expresión de clase identifica una referencia ABF seguida de ocho números y una letra; no son datos personales reales.

```powershell
& ".\lab-05\demo-01-clasificacion\scripts\Test-SensitivePattern.ps1" 
```

**Ruta gráfica:** Abrir ../data/SIT-Match.txt y SIT-NearMiss.txt. Comparar manualmente.

**Resultado esperado:** Todas las filas Pass=True; no constituye evidencia de Purview.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 2. Registrar línea base (READ)

Ejecuta el inventario autenticado en consola limpia; no concede permisos. En portal verifica roles y los dos usuarios, uno miembro y otro fuera.

```powershell
.\Test-DemoRequisitos.ps1 -Demo 05.01
if ($LASTEXITCODE -ne 0) { throw "Validador no completado; revisa requisitos." }
& ".\lab-05\scripts\Get-PurviewSnapshot.ps1" -Tenant $tenant -AdminAlias $alias -Mode Classification
```

**Ruta gráfica:** Purview → Solutions → Information Protection → Classifiers / Sensitivity labels. Exchange admin center → Recipients → Groups.

**Resultado esperado:** Inventario y alcance de pruebas; si falta un rol, usar simulación.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://learn.microsoft.com/powershell/module/exchange/connect-ippssession)

## 3. Crear y probar SIT propio (PORTAL)

En tenant dedicado y autorizado, crea AB650-L5-Reference. Crea un patrón de confianza alta cuya expresión primaria sea (?i)\bABF-[0-9]{8}-[A-Z]\b (si el editor exige opción de insensibilidad, configúrala allí). Prueba SIT-Match.txt y SIT-NearMiss.txt con el probador real, registra resultado. No alteres tipos existentes. Si faltan permisos, conserva únicamente prueba local.

**Ruta gráfica:** Information Protection → Classifiers → Sensitive info types → Create sensitive info type → Patterns → Regular expression → Test.

**Resultado esperado:** Candidatos coinciden y negativos no, solo si el probador lo confirma.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 4. Crear etiqueta y publicación acotadas (PORTAL)

Si autorizado crea grupo mail-enabled AB650-L5-IP-Test solo con usuario de prueba autorizado; verifica SMTP y miembros. Crea AB650-L5-Finance con alcance Items, cifrado y permisos asignados ahora únicamente a ese grupo (lectura o edición según ejercicio). Publica mediante AB650-L5-Publish exclusivamente al grupo y registra IDs. Nunca uses Todos; si no puedes seleccionar alcance exacto, no publiques.

**Ruta gráfica:** Exchange admin center → Recipients → Groups → Add group; Purview → Information Protection → Sensitivity labels → Create label → Apply encryption; Label policies → Publish labels → seleccionar grupo.

**Resultado esperado:** Etiqueta publicada solo al grupo; espera disponibilidad, sin cambios globales.

[Portal](https://purview.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## 5. Verificar desde dos perfiles (PORTAL)

Sube una copia de Finance-Test-Only.txt convertida a documento Word a un sitio de prueba compartido a las dos cuentas; el usuario autorizado aplica la etiqueta y abre el archivo. Prueba acceso con la segunda cuenta en sesión separada. No usar admin para probar. Si Office web no admite el flujo o la publicación está pendiente, registra pendiente y explica matriz local, no declares denegación real. Conserva objetos propios hasta cierre Lab 7.

**Ruta gráfica:** Microsoft 365 → Word → Sensitivity; SharePoint sitio de prueba → Manage access; sesión InPrivate segundo usuario.

**Resultado esperado:** Acceso permitido/denegado por protección solo cuando se verifica; permisos del sitio y cifrado son controles diferentes.

[Portal](https://m365.cloud.microsoft/chat) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)

## Evaluación

**Pregunta:** ¿Detectar una referencia por SIT cifra automáticamente el archivo?

**Respuesta:** No. La clasificación identifica información; la etiqueta y su configuración de protección determinan el cifrado y los derechos.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP2/05-protect-govern-information.html)
