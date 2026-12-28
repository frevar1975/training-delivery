# Demo 23 · Just-in-Time (JIT) y Trusted Launch

**TENANT AZURE** · PPT 07, diapositivas 3–14 y 40–42 · 25 min estimados (aprovisionamiento/propagación aparte).

![Arquitectura](../../arquitecturas/demo-23.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Los puertos administrativos permanentemente abiertos aumentan la superficie de exposición.

Limitar acceso por origen y duración con JIT; comprobar el NSG y proteger el arranque con Trusted Launch.

**Analogía:** Un guardia permite entrar solo al visitante autorizado, durante la reserva; la puerta vuelve a cerrarse.

**Requisitos:** Azure CLI, PowerShell 7, permisos de VM/red y Network Watcher, clave SSH pública (id_ed25519.pub o id_rsa.pub), cuota de VM Gen2 compatible. JIT solo si Defender for Servers Plan 2 está autorizado y habilitado.

**Costos:** VM y disco generan cargos. Plan 2 puede generar cargos en toda la suscripción; NO se activa desde el laboratorio. Sin P2, realiza la prueba inicial y explica JIT con el diagrama.

## Antes de ejecutar

Abre PowerShell 7; se utiliza el archivo privado de perfiles, no el tenant MCT.

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
```

Las acciones de escritura piden -Apply y confirmación; el portal no ejecuta automáticamente los pasos manuales.

## Pasos

### 1. Comprobar plan y grupo

Identifica Free, P1 o P2. No confundir un plan activo con JIT configurado en la VM.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Inspect
```

**Portal:** Defender for Cloud → Environment settings → suscripción → Defender plans → Servers.

**Evidencia:** Plan y subplan reales; si no es P2, no habilitarlo sin autorización específica.

### 2. Crear VM privada con Trusted Launch

VM separada de Demo 12, NSG propio, sin IP pública ni contraseña. Secure Boot y vTPM explícitos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Prepare -Apply
```

**Portal:** Virtual machines → vm-sc500-jit → Overview / Security; Networking → Network settings.

**Evidencia:** VM Gen2, TrustedLaunch, Secure Boot y vTPM true; NIC sin IP pública.

### 3. Prueba inicial: TCP 22 denegado

Simula paquete TCP desde 198.51.100.10:60000 hacia la IP privada de la VM:22. Es una IP reservada de documentación, no un cliente real.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Probe
```

**Portal:** Network Watcher → IP flow verify → VM de Demo 23; TCP, Inbound, local port 22, remote IP 198.51.100.10, remote port 60000.

**Evidencia:** Deny y nombre de regla. Si Allow, no configurar JIT hasta revisar reglas efectivas.

### 4. Habilitar y solicitar JIT (solo P2)

Acción manual, solo si el plan P2 ya está habilitado y autorizado. Configura únicamente vm-sc500-jit, TCP 22, duración máxima 1 hora, origen /32 de prueba. Solicita acceso para ese origen; no usar Any ni abrir IP pública. Si el portal no admite ese origen, no solicites acceso y documenta la limitación.

**Portal:** Defender for Cloud → Workload protections → Just-in-time VM access → Not configured → seleccionar exclusivamente vm-sc500-jit → Enable JIT. En Configured, Request access para 22 y 198.51.100.10/32 (si admite rango personalizado).

**Evidencia:** Política JIT de esa VM y solicitud registrada. Si no se dispone de P2 o la VM no es elegible, evidencia de bloqueo; no simular éxito.

### 5. Verificar antes, durante y después

Repite exactamente el mismo IP flow. Compara regla y access. Repite tras expiración, o revoca desde JIT si el portal lo permite y comprueba el cierre. No es una conexión SSH real.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Probe
```

**Portal:** NSG → Inbound security rules; Defender for Cloud → JIT; Activity log. Repetir IP flow verify al expirar.

**Evidencia:** Objetivo: Deny → Allow temporal → Deny, solo si se observaron los tres resultados. Si no, registrar valores reales y causa.

### 6. Retirar recursos de JIT

Deshabilita/retira solo la entrada JIT de la VM en portal (nunca una política compartida). Después borra el grupo marcado del Demo 23. Si usarás Demo 25, pospone la limpieza hasta acabarlo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Cleanup -Apply
```

**Portal:** JIT → vm-sc500-jit → Remove/configuración; Resource groups → grupo exacto; verificar eliminación.

**Evidencia:** No queda regla temporal de la VM, ni RG después de la eliminación. No modificar el plan P2.

## Errores frecuentes

- **JIT no disponible / Free / P1:** P2 requiere licencia Azure y autorización presupuestaria. No activar por el demo; continuar con explicación y prueba NSG.
- **VMSizeNotAvailable / Trusted Launch incompatible:** Consulta disponibilidad de tamaño Gen2 compatible y cuota; no degradar protección ni crear otra VM sin limpiar.
- **IP flow no cambia:** Revisar origen, puerto, expiración y regla efectiva; una simulación NSG no garantiza acceso SSH real.
- **Network Watcher no disponible:** Activación regional y permisos; usar portal solo con autorización.

## Referencias Microsoft Learn

- [JIT en Defender for Cloud](https://learn.microsoft.com/azure/defender-for-cloud/just-in-time-access-usage)
- [Trusted Launch](https://learn.microsoft.com/azure/virtual-machines/trusted-launch-portal)

No se ha ejecutado en tu suscripción. Documentar resultados reales y limitaciones; no marcar como completado lo que no se verificó.
