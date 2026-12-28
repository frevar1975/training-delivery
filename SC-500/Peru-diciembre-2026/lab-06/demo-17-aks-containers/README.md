# SC-500 · Demo 17 — AKS, ACR y Defender for Containers

Clase 6 · 6 ene 2027 · propuesta · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. El tenant anterior de AB-650 se conserva; solo se usa su directorio para ARM si realmente es el de la suscripción autorizada.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una carga de contenedor depende de imágenes y configuraciones expuestas.
- **Solución:** Inspeccionar clúster, registro, acceso y Defender; corregir alcance de red y credenciales.
- **Analogía:** El contenedor es un paquete; su registro es el almacén que también necesita control.
- **Arquitectura:** AKS workload → ACR registry → Identidad / red → Defender for Containers

![Arquitectura de práctica — AKS, ACR y Defender for Containers](../../arquitecturas/demo-17.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-17.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
AKS/ACR de laboratorio preaprovisionados; permisos de lectura y administración controlada. Defender y SKU ACR premium pueden facturar.

**Costo y alcance:** Usar clúster preaprovisionado; AKS/ACR/Defender pueden facturar. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-06\demo-17-aks-containers\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 17 -Action Inspect -TenantId $tenantAzure -SubscriptionId $subscriptionAzure
```

**Ruta gráfica:** Azure → All resources → filtrar tipo y grupo de práctica.

**Resultado esperado:** Inventario de recursos candidatos y sus RG; no se crea ni cambia ninguno.

## 2. Revisar identidad y ACR

**Qué y por qué:** Distinguir credencial de administrador de identidad con permiso AcrPull.

**Ruta gráfica:** ACR → Access keys e IAM; AKS → Properties / identity; revisar roles y dependencias antes de cambiar.

**Resultado esperado:** Admin user Disabled si aplicación no lo necesita, identidad de kubelet autorizada para pull.

## 3. Corregir acceso del registro

**Qué y por qué:** Nunca cerrar red hasta comprobar conectividad AKS→ACR y SKU adecuado.

**Ruta gráfica:** ACR → Networking; Access keys → Admin user Disabled; AKS → revisar estado de workloads e imágenes.

**Resultado esperado:** Private endpoint/Selected networks revisado y pull legítimo comprobado; admin user deshabilitado solo en registro dedicado.

## 4. Defender for Containers

**Qué y por qué:** Revisar sensor/agentless, cobertura de Kubernetes y evaluación de vulnerabilidades del registro. Activar únicamente con autorización de costo.

**Ruta gráfica:** Defender for Cloud → Environment settings → Containers; Inventory / Recommendations → filtrar AKS y ACR.

**Resultado esperado:** Plan y cobertura visibles; findings solo si existen.

## 5. Validación y restauración

**Qué y por qué:** Si falla ImagePullBackOff, revisar roles, red, DNS y tags/imagen antes de revertir.

**Ruta gráfica:** AKS → Workloads, Events; ACR → Repositories; restaurar línea base autorizada.

**Resultado esperado:** Pods saludables o causa registrada; revertir únicamente configuración de práctica, no borrar clúster preaprovisionado.

## Errores y corrección

- **ImagePullBackOff**: Comprueba identidad AcrPull, DNS red privada, nombre/tag de imagen y permisos.
- **No aparecen findings**: Escaneo asíncrono; plan/cobertura y artefactos soportados.
- **ACR Private Endpoint no disponible**: SKU/política no compatible; no ampliar red automáticamente.

## Fuente oficial
- [Secure Container Workloads with AKS and Defender – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
