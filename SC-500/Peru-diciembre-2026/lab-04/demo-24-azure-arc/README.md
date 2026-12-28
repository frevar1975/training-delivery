# Demo 24 · Azure Arc para servidores híbridos

**TENANT AZURE** · PPT 07, diapositivas 15–22 · 20 min estimados (aprovisionamiento/propagación aparte).

![Arquitectura](../../arquitecturas/demo-24.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Servidores fuera de Azure quedan dispersos y sin inventario central.

Registrar un servidor externo desechable mediante Connected Machine agent y visualizar identidad ARM, estado y opciones de gobierno.

**Analogía:** Una sucursal conserva su edificio, pero pasa a aparecer en el inventario de la sede central.

**Requisitos:** Servidor Windows/Linux externo de práctica compatible (Hyper-V/local u otra nube), permisos de onboarding Azure Arc, salida HTTPS según requisitos y acceso administrativo al servidor. No instalar en el portátil del instructor.

**Costos:** Arc básico puede tener servicios asociados facturables. No habilitar extensiones, Machine Configuration, Log Analytics ni Defender sin autorización. Si no hay servidor externo, preparar RG y mostrar generación del script sin ejecutarlo.

## Antes de ejecutar

Si realizaste el ciclo de servidores, confirma primero [VerifyCleanup de Demo 23](../demo-23-jit-vm/index.html#step-12). Este ejercicio no necesita Defender for Servers Plan 2.

Abre PowerShell 7; se utiliza el archivo privado de perfiles, no el tenant MCT.

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
```

Las acciones de escritura piden -Apply y confirmación; el portal no ejecuta automáticamente los pasos manuales.

## Pasos

### 1. Revisar proveedores y contexto

Identifica proveedores necesarios y si existe el grupo. Un proveedor no registrado no se cambia automáticamente.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 24 -Action Inspect
```

**Portal:** Subscriptions → Resource providers; Azure Arc → Machines.

**Evidencia:** Estados de registro observados; si falta alguno, revisa requisitos y autorización antes de registrarlo.

### 2. Preparar grupo exclusivo

Crear solo el RG marcado, registrar su nombre exacto. No provisiona VM ni instala software.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 24 -Action Prepare -Apply
```

**Portal:** Azure Arc → Machines → Add/Create → Add a machine; selecciona el grupo de Demo 24.

**Evidencia:** Grupo existente, aún sin servidores.

### 3. Onboarding del servidor externo

Genera el script de onboarding desde Azure Arc, selecciona sistema operativo, región y RG. Revísalo y ejecútalo como administrador SOLO dentro de la VM externa aprobada, autenticando con TENANT AZURE. No compartas tokens ni reutilices un script de otro directorio.

**Portal:** Azure Arc → Machines → Add a machine → Generate script → descargar y transferir a la VM externa. Si no hay máquina, detenerse antes de ejecutar.

**Evidencia:** El agente reporta estado y recurso; en la VM ejecutar azcmagent show. Sin servidor externo, marcar paso pendiente.

### 4. Comprobar conexión y gobierno

Consulta el recurso HybridCompute. Distingue Arc de una VM Azure y Machine Configuration de una política ARM.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 24 -Action Validate
```

**Portal:** Azure Arc → Machines → seleccionar servidor de práctica → Overview; Azure Policy/Machine Configuration únicamente inspeccionar.

**Evidencia:** Connected, sistema operativo y versión del agente; no instalar extensiones ni asignar políticas.

### 5. Desconectar y limpiar

En el servidor externo de práctica ejecutar azcmagent disconnect con permisos; confirmar que desapareció de Arc. Si queda objeto desconectado, retirar únicamente ese objeto desde portal. No tocar otros servidores. El script rechaza borrar el grupo si todavía existen máquinas.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 24 -Action Cleanup -Apply
```

**Portal:** Azure Arc → Machines → servidor exacto; confirmar que no queda entrada del lab. Luego ejecutar Cleanup y desinstalar agente solo en la VM externa si procede.

**Evidencia:** No quedan recursos Arc de la demo ni RG; servidor externo no se elimina por Azure.

## Errores frecuentes

- **Provider not registered:** Verificar proveedores requeridos en la documentación; registrar solo previa autorización.
- **Disconnected / azcmagent error:** Revisar DNS, salida HTTPS, reloj, proxy, credenciales y requisitos del SO desde la VM externa.
- **AuthorizationFailed:** Usar cuenta autorizada del directorio Azure y permisos de onboarding en el RG; no reutilizar admin MCT.
- **Sin VM externa:** Demostración parcial del portal; no inventar un estado Connected.

## Referencias Microsoft Learn

- [Requisitos de Azure Arc](https://learn.microsoft.com/azure/azure-arc/servers/prerequisites)
- [Conectar un servidor con el portal](https://learn.microsoft.com/azure/azure-arc/servers/onboard-portal)

No se ha ejecutado en tu suscripción. Documentar resultados reales y limitaciones; no marcar como completado lo que no se verificó.
