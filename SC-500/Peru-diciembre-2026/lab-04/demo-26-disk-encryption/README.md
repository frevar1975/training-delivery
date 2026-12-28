# Demo 26 · Cifrado de discos: PMK, CMK y Trusted Launch

**TENANT AZURE** · PPT 07, diapositivas 35–42 · 30 min estimados (aprovisionamiento/propagación aparte).

![Arquitectura](../../arquitecturas/demo-26.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Cifrar datos no es lo mismo que controlar la clave ni proteger la cadena de arranque.

Comparar dos discos vacíos SSE: clave de plataforma frente a clave del cliente mediante Key Vault y Disk Encryption Set, y revisar Trusted Launch de Demo 23.

**Analogía:** Ambas cajas están cerradas; en una la llave la gestiona el proveedor y en otra la empresa.

**Requisitos:** Permisos de Compute, Key Vault RBAC y asignación de roles limitados al vault de demo; región compatible. Cuenta de Azure autenticada como usuario. Purge Protection es obligatoria para este escenario y no se desactiva.

**Costos:** Dos discos de 4 GiB, vault y operaciones de claves facturables. No adjuntar a ninguna VM. El vault eliminado conserva protección de purga durante retención; no purgar ni reutilizar nombres a la fuerza.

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

### 1. Inspeccionar y explicar PMK vs CMK

Ambos usan cifrado del lado del servidor en reposo. CMK agrega control sobre la clave; no es encriptación de host ni ADE.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action Inspect
```

**Portal:** Disks → Encryption; Key Vault → Access configuration; Disk Encryption Sets.

**Evidencia:** Grupo ausente o inventario de práctica; no tocar discos existentes.

### 2. Crear disco PMK y Key Vault

Crear disco vacío, vault RBAC con Purge Protection y rol Crypto Officer únicamente al usuario actual dentro de ese vault.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action Prepare -Apply
```

**Portal:** Disks → disk-sc500-pmk → Encryption; Key Vault → Properties / Access control.

**Evidencia:** Disco PMK; vault RBAC y Purge Protection; rol específico. Esperar propagación RBAC.

### 3. Crear clave y DES con identidad administrada

Clave RSA de prueba sin exportarla; crear DES y asignar Key Vault Crypto Service Encryption User a la identidad del DES dentro del vault.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action ConfigureKey -Apply
```

**Portal:** Key Vault → Keys → sc500-disk-key; Disk Encryption Sets → des-sc500-cmk → Identity; Key Vault → Access control.

**Evidencia:** DES referencia la clave y la identidad tiene rol de cifrado; esperar RBAC.

### 4. Crear segundo disco cifrado con CMK

Disco vacío de 4 GiB con referencia al DES; no tocar discos de otras VM.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action CreateCmkDisk -Apply
```

**Portal:** Disks → Create → Encryption → Customer-managed key → DES de demo.

**Evidencia:** disk-sc500-cmk creado, sin adjuntar.

### 5. Comparar evidencia de cifrado

Consulta encryption.type, diskEncryptionSetId y estado. PMK y CMK deben estar Unattached.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action Validate
```

**Portal:** Disks → Encryption, repetir para PMK y CMK.

**Evidencia:** EncryptionAtRestWithPlatformKey vs EncryptionAtRestWithCustomerKey; CMK referencia el DES exacto.

### 6. Diferenciar Trusted Launch, SSE, cifrado de host y ADE

Si se creó vm-sc500-jit del Demo 23, mostrar Security type, Secure Boot y vTPM. SSE cifra discos en reposo; encryption at host cubre cachés y disco temporal según soporte; ADE es cifrado dentro del SO, no se despliega. Bastion proporciona acceso administrativo privado, no cifrado de disco.

**Portal:** Virtual machines → vm-sc500-jit → Overview / Security (si existe); no modificar. Mostrar Bastion solo como arquitectura, no desplegar por costo.

**Evidencia:** Alumno distingue controles y su objetivo. Secure Boot/vTPM verificados solo si VM existe.

### 7. Eliminar discos y recursos de práctica

Eliminar primero discos no adjuntos, luego grupo marcado. No purgar el vault. Verificar eliminación y que no quede recurso facturable.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 26 -Action Cleanup -Apply
```

**Portal:** Resource groups → grupo de Demo 26; Key Vault → Manage deleted vaults (solo verificar retención).

**Evidencia:** Discos y RG eliminados; vault puede seguir soft-deleted protegido durante retención.

## Errores frecuentes

- **Forbidden / key access:** Esperar propagación RBAC; comprobar rol Crypto Officer y Crypto Service Encryption User en vault exacto; no cambiar a Access Policies ni abrir red.
- **Key Vault name unavailable:** Nombre global reservado o vault soft-deleted; no purgar. Revisa región y nombre, detén la práctica si hay conflicto.
- **DiskEncryptionSet not ready:** Comprobar identidad, key URL versionada y región; reintentar después de propagación.
- **Disco adjunto:** Cleanup se bloquea; no desconectar una VM ni borrar discos ajenos.

## Referencias Microsoft Learn

- [Cifrado de discos y CMK](https://learn.microsoft.com/azure/virtual-machines/disk-encryption)
- [Disk Encryption Set CLI](https://learn.microsoft.com/cli/azure/disk-encryption-set)
- [Trusted Launch](https://learn.microsoft.com/azure/virtual-machines/trusted-launch-portal)

No se ha ejecutado en tu suscripción. Documentar resultados reales y limitaciones; no marcar como completado lo que no se verificó.
