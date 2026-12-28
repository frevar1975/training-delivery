# SC-500 · Demo 15 — AI Gateway y seguridad de Foundry

Clase 6 · 6 ene 2027 · propuesta · duración estimada 60 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

**Aplicación a este demo:** Foundry, APIM y sus identidades pertenecen a Azure; Microsoft 365 Copilot del MCT no sustituye cuota/modelos/capacidad Foundry.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Un endpoint GenAI acepta llamadas anónimas y consumo sin límite.
- **Solución:** Autenticación APIM, presupuesto de tokens, guardrails y Defender.
- **Analogía:** Control de entrada, contador de consumo y filtro de contenido son tres capas distintas.
- **Arquitectura:** Cliente con llave → APIM AI Gateway → Foundry guardrail → Defender for AI

![Arquitectura de práctica — AI Gateway y seguridad de modelos Foundry](../../arquitecturas/demo-15.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-15.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
APIM y Foundry/modelo de laboratorio preaprovisionados, permiso de configuración, cuota y licencia de Defender. No crear APIM costoso automáticamente.

**Costo y alcance:** APIM, inferencia y Defender pueden generar costos altos; usa lab preaprovisionado. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-06\demo-15-foundry-ai-gateway\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 15 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Detectar la línea base

**Qué y por qué:** Verificar endpoint exacto, backend y credencial configurada sin mostrarla; comprobar si API exige subscription.

**Ruta gráfica:** Azure → API Management → APIs → API de lab → Settings / Test; Foundry → Models + endpoints.

**Resultado esperado:** Se documenta si una llamada sin llave permite acceso; no probar contra endpoints ajenos.

## 3. Exigir autenticación y rate limit

**Qué y por qué:** Crear política en API de lab solamente y conservar las políticas previas/backend. Límite de 500 tokens/min por suscripción ilustrativo; usar política llm-token-limit si compatible con SKU/API.

**Ruta gráfica:** APIM → APIs → Settings → Subscription required; Design → All operations → inbound policy → insertar política LLM token limit mediante editor, conservar base y backend. Guardar copia previa y prueba breve.

**Resultado esperado:** Sin llave, 401 o 403; con llave válida, respuesta normal; al superar límite autorizado, 429.

## 4. Configurar guardrail y Prompt Shields

**Qué y por qué:** Crear filtro propio, umbrales Medium y detección de ataques directos/indirectos cuando soportada; asignarlo al deployment de prueba.

**Ruta gráfica:** Foundry → Protect and govern → Guardrails + controls → Content filters; elegir conexión/modelo correcto y aplicar al deployment.

**Resultado esperado:** Filtro aplicado al deployment; prueba benigna permitida; prueba de seguridad solo fixture oficial autorizado.

## 5. Revisar Defender for AI

**Qué y por qué:** Prevención del gateway y filtros no reemplazan detección. Activar plan solo en suscripción exclusiva autorizada y revisar costo.

**Ruta gráfica:** Defender for Cloud → Environment settings → suscripción → AI Services.

**Resultado esperado:** Configuración del plan registrada; alertas no garantizadas inmediatamente.

## 6. Restaurar cambios

**Qué y por qué:** Restaurar política APIM anterior, retirar suscripción/key de test y filtro solo si creado.

**Ruta gráfica:** APIM → Policy editor / Subscriptions; Foundry → deployment → filtro anterior. No borrar recursos preaprovisionados.

**Resultado esperado:** Backend queda operativo y configuración previa conservada.

## Errores y corrección

- **401 / 403**: Revisar subscription required, llave y backend; no publicar llaves.
- **429**: Límite APIM o cuota del modelo; revisar cabeceras y telemetría, no deshabilitar límite.
- **Filtro no disponible**: Modelo/conexión/región/SKU incompatible; validar capacidades en portal.
- **Defender sin alertas**: Ingestión y condiciones de detección; no generar tráfico dañino.

## Fuente oficial
- [AI Gateway and Foundry Security (3C) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
