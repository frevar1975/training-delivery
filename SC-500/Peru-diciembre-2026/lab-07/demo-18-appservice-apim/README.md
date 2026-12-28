# SC-500 · Demo 18 — App Services, WAF y API Management

Clase 7 · 11 ene 2027 · propuesta · duración estimada 50 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

**Aplicación a este demo:** App Service Authentication y registro de aplicación de este backend deben usar el directorio de la suscripción Azure; no reutilizar el registro de Demo 04 del MCT.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una API web pública no controla identidad, tráfico ni acceso directo al backend.
- **Solución:** WAF, autenticación Entra, restricciones de red y subscription key APIM.
- **Analogía:** Vigilancia en entrada, credencial del visitante y puerta de servicio restringida.
- **Arquitectura:** Cliente → WAF / APIM → App Service Auth → Backend restringido

![Arquitectura de práctica — Protección de aplicaciones web y APIs](../../arquitecturas/demo-18.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-18.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
App Service/APIM/WAF de laboratorio o preaprovisionados; no desplegar WAF/APIM facturable ni bloquear apps existentes.

**Costo y alcance:** Usar servicios existentes, WAF y APIM pueden tener cargos altos. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-07\demo-18-appservice-apim\index.html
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

## 1. Inspeccionar recursos y contexto

**Qué y por qué:** Solo lectura en la suscripción seleccionada; identifica exclusivamente recursos de laboratorio.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 18 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Comprobar WAF Detection

**Qué y por qué:** Inspeccionar modo y registros; usar fixture benigno de laboratorio.

**Ruta gráfica:** Application Gateway/Front Door → WAF policy → Mode Detection; diagnostics/logs.

**Resultado esperado:** Detection registra coincidencias; Prevention puede bloquear. No afirmar bloqueo sin evento.

## 3. Comparar Prevention

**Qué y por qué:** Solo en WAF dedicado y con prueba autorizada, respaldar política, cambiar modo y repetir la solicitud de laboratorio prevista por el proveedor.

**Ruta gráfica:** WAF policy → Mode Prevention → Save → logs/metrics; volver al modo anterior si necesario.

**Resultado esperado:** Evento WAF y rechazo si coincide con regla; tráfico normal permitido.

## 4. Entra Authentication

**Qué y por qué:** Activar App Service Authentication con proveedor Microsoft; limitar usuarios/aplicación y acceso no autenticado.

**Ruta gráfica:** App Service → Authentication → Add identity provider Microsoft → require authentication; app registration autorizada.

**Resultado esperado:** Solicitud sin identidad rechazada o redirigida; usuario autorizado accede.

## 5. Restringir red y API

**Qué y por qué:** Agregar regla para origen confiable APIM (según red real) antes de default deny. API subscription required; mantener endpoint de prueba.

**Ruta gráfica:** App Service → Networking → Access restrictions; APIM → API settings → Subscription required y Test. No pegar key en documentación.

**Resultado esperado:** APIM autorizado llega al backend; llamada directa no permitida; API sin llave 401/403.

## 6. Restaurar y validar

**Qué y por qué:** Revertir solo cambios de demo conforme a línea base.

**Ruta gráfica:** WAF policy, App Service Auth/Networking y APIM → inspeccionar estado; retirar suscripción de prueba.

**Resultado esperado:** Endpoint operativo y seguridad final documentada.

## Errores y corrección

- **403 backend**: Validar origen APIM, orden de reglas y auth; no renunciar al control de red.
- **Redirect loop**: Revisar redirect URI y configuración Auth de Entra.
- **WAF sin registro**: Verificar diagnósticos/destino y modo.

## Fuente oficial
- [Secure Azure App Services and API Management – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
