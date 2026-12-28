# Demo 23 · Just-in-Time (JIT) y Trusted Launch

**TENANT AZURE** · PPT 07, diapositivas 3–14 y 40–42 · 40 min + aprovisionamiento.

![Arquitectura](../../arquitecturas/demo-23.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Los puertos administrativos permanentemente abiertos aumentan la superficie de exposición.

Limitar acceso por origen y duración con JIT; comprobar el NSG y proteger el arranque con Trusted Launch.

**Analogía:** Un guardia permite entrar solo al visitante autorizado, durante la reserva; la puerta vuelve a cerrarse.

**Requisitos:** Azure CLI, PowerShell 7, permisos de VM/red y Network Watcher, clave SSH pública (id_ed25519.pub o id_rsa.pub), cuota de VM Gen2 compatible. JIT solo si Defender for Servers Plan 2 está autorizado y habilitado.

**Costos:** VM, disco y Defender P2 facturan según consumo y condiciones. La suscripción Visual Studio de práctica debe tener saldo elegible, límite de gasto y sin otros servidores afectados. No hay prueba restante en el contexto observado; volver a comprobar. Activa P2 con confirmación explícita, usa una VM y restaura Free inmediatamente al finalizar. No se crea NAT Gateway, Firewall, Bastion ni IP pública.

## Antes de ejecutar

Abre PowerShell 7; se utiliza el archivo privado de perfiles, no el tenant MCT.

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
```

Las acciones de escritura piden -Apply y confirmación; el portal no ejecuta automáticamente los pasos manuales. Si el saldo o el alcance no son adecuados, detenerse. Se usa el perfil privado, no se guarda en GitHub ningún ID, UPN, saldo o credencial.

## Pasos

### 1. Preflight: saldo, plan e inventario

En Visual Studio Enterprise revisa Cost Management + Billing → créditos/saldo y límite de gasto. El ejemplo observado era Free, 0 de prueba y sin VMs/Arc/VMSS/conectores. El script vuelve a comprobar todo; si hay recursos de otros equipos, detente. En ausencia de clave pública, usa ssh-keygen -t ed25519 (no sobrescribas una existente).

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Inspect
```

**Portal:** Defender for Cloud → Environment settings → suscripción Azure guardada → Defender plans → Servers; Inventory → revisar servidores y direct onboarding de MDE. No habilitar otros planes ni quitar límite de gasto.

**Evidencia:** Valores actuales, inventario de práctica vacío y clave SSH existente. El crédito disponible lo confirma el instructor, no el script.

### 2. Habilitar temporalmente Defender for Servers P2

Únicamente si saldo y uso dev/test autorizados, y no hay servidores de terceros. Escribe SC500-23-EnableP2 y ACEPTO-P2-TEMPORAL. Si ya lo habilitaste manualmente para esta práctica desde Free, escribe ADOPTAR-P2-DEMO23 cuando se te pida; nunca adoptes un plan corporativo ya activo. Se registra el plan inicial en archivo privado antes de cambiarlo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action EnableP2 -Apply
```

**Portal:** Defender for Cloud → Environment settings → suscripción → Defender plans → Servers → Plan 2 → Settings. Comprueba agentless scanning. No actives otros planes. Si falla CLI, ejecuta Inspect y conserva el registro; no repitas a ciegas.

**Evidencia:** pricingTier Standard, subPlan P2. No equivale a cobertura real ni hallazgos. El plan afecta la suscripción; se solicitará AgentlessVmScanning.

### 3. Crear UNA VM privada con Trusted Launch

Confirma SC500-23-Prepare. Crea el RG dedicado, VNet, NSG, NIC y VM Ubuntu Gen2 Standard_B2s con disco Standard SSD. Sin IP pública, NAT Gateway, Bastion ni contraseña. Reutiliza esta VM en Demo 25, no crea otra.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Prepare -Apply
```

**Portal:** Virtual machines → vm-sc500-jit → Overview / Security: Trusted Launch; Networking → Network settings: NIC, NSG, dirección privada.

**Evidencia:** TrustedLaunch, SecureBoot true y vTPM true. NIC sin IP pública. Si la región/cuota/SKU no admite creación, detente y ejecuta la limpieza y reversión al abandonar.

### 4. Prueba inicial: SSH bloqueado

IP flow verify simula un paquete TCP desde 198.51.100.10:60000 hacia IP privada de VM:22. Compara otro escenario desde 203.0.113.10:60000. Ambas IP son documentación, no clientes reales.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action ProbeBefore
```

**Portal:** Network Watcher → IP flow verify → VM vm-sc500-jit → TCP → Inbound → Local port 22 → Remote IP 198.51.100.10 → Remote port 60000; repetir otro origen.

**Evidencia:** Deny para ambos orígenes y nombre de regla. Si Allow, detente y revisa NSG. No se realiza SSH desde Internet.

### 5. Configurar JIT solo para TCP/22

Confirma SC500-23-ConfigureJit. API de Defender obtiene su región de datos y crea la política default solamente en el RG exclusivo. Limita TCP/22 al origen de documentación /32 y un máximo de cinco minutos. No modifica una política ajena. No abras Any, RDP ni IP pública.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action ConfigureJit -Apply
```

**Portal:** Defender for Cloud → Workload protections → Just-in-time VM access → Not configured → vm-sc500-jit → Enable JIT. Si la API falla y usas portal, quita puertos preseleccionados y conserva únicamente TCP/22, origen 198.51.100.10/32, máximo 5 min; si el portal no admite ese límite, no sustituyas por Any, documenta y limpia.

**Evidencia:** Política exacta, una VM, TCP 22, un origen /32, PT5M. Si el portal no admite configuración exacta, detente.

### 6. Solicitar ventana de cinco minutos

Confirma SC500-23-RequestJit. El script comprueba los dos Deny, limita la solicitud al mismo origen, TCP/22 y PT5M. Prepara el siguiente comando para ejecutarlo inmediatamente. No repitas solicitud si hay una ventana activa.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action RequestJit -Apply
```

**Portal:** Configured → elegir vm-sc500-jit → Request access → puerto 22, origen personalizado 198.51.100.10/32 y cinco minutos → Open ports. Usa CLI O portal, nunca ambos para la misma ventana.

**Evidencia:** Solicitud JIT registrada; compara fecha de expiración real, no conexión SSH.

### 7. Durante la ventana: comprobar Allow / Deny

Ejecuta inmediatamente después de RequestJit. Si el primer resultado todavía es Deny, espera unos segundos y repite ProbeDuring (lectura). No abras tráfico general ni prolongues la ventana artificialmente.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action ProbeDuring
```

**Portal:** Network Watcher → IP flow verify con mismos parámetros; NSG → Inbound security rules → observar la regla JIT.

**Evidencia:** 198.51.100.10 = Allow; 203.0.113.10 = Deny. Si no se observa, queda evidencia pendiente con los valores reales.

### 8. Esperar expiración y comprobar cierre

Espera a que expire la ventana de cinco minutos (puede tardar algo más en propagarse). Repite exactamente la prueba, sin iniciar otra solicitud. Aprovecha el intervalo para explicar P1/P2.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action ProbeAfter
```

**Portal:** Defender for Cloud → JIT VM access → comprobar solicitud/fin; Network Watcher → IP flow verify.

**Evidencia:** Deny para ambos orígenes. Diferencia acceso temporal de una regla permanentemente abierta.

### 9. Pasar al Demo 25 sin borrar ni crear otra VM

Ya comprobaste JIT y Trusted Launch. Ahora revisa Defender for Servers, cobertura individual, escaneo y recomendaciones de la misma VM. Si no hay hallazgos, documenta pendiente; no necesitas dejar la VM encendida hasta el próximo escaneo.

[Continuar con Demo 25](../demo-25-defender-servers/index.html).

**Portal:** Abre Demo 25 y vuelve a este paso de cierre al terminar.

**Evidencia:** Evidencia del Demo 25 o limitación registrada. El Demo 25 no crea recursos.

### 10. Eliminar grupo de práctica (VM, disco, red y JIT)

Solo después del Demo 25 o si abortas la práctica. Confirma SC500-23-Cleanup. Se retira la política JIT del grupo dedicado y comienza la eliminación del RG marcado. Comprueba que no haya recursos inesperados. Si la API falla, revisa la política y el RG exactos en portal; no borres otros grupos.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action Cleanup -Apply
```

**Portal:** Defender for Cloud → JIT → VM de la demo; Resource groups → rg-sc500-pe-23-… → Delete. No borrar Network Watcher compartido.

**Evidencia:** Eliminación iniciada o grupo inexistente. La confirmación final está en VerifyCleanup.

### 11. Restaurar Defender for Servers al plan Free

Confirma SC500-23-RestoreFree y RESTAURAR-FREE. No espera la eliminación del RG (puede tardar). Solo restaura si el archivo privado confirma que el plan era Free y no hay servidores ajenos; si ya está Free, no altera nada. Si el RG no se borró, todavía hay otros cargos posibles.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action RestoreFree -Apply
```

**Portal:** Defender for Cloud → Environment settings → suscripción → Servers → Off → Save, solo si el plan era Free antes de esta práctica. El script no altera otros planes.

**Evidencia:** pricingTier Free confirmado. Registro privado de reversión retirado únicamente después de la verificación.

### 12. Cierre: sin RG y con plan Free

Comprueba ausencia del grupo, plan Free y ausencia del registro pendiente. Si el grupo está en borrado, espera y repite. Si queda P2, ejecuta RestoreFree; si hay otro servidor o plan ajeno, revisa manualmente con su responsable, no fuerces el cambio.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 23 -Action VerifyCleanup
```

**Portal:** Resource groups → buscar grupo exacto; Defender for Cloud → Environment settings → Servers Off; Cost Management → Cost analysis. La facturación puede retrasarse.

**Evidencia:** Grupo ausente + plan Free + registro cerrado. No equivale a factura cero, comprueba costos cuando se procesen.

## Cierre de emergencia

Si falla cualquier paso o debes terminar, ejecuta desde la raíz (mismo perfil Azure):

```powershell
.\Invoke-SC500Demo.ps1 -Demo 23 -Action Cleanup -Apply
.\Invoke-SC500Demo.ps1 -Demo 23 -Action RestoreFree -Apply
.\Invoke-SC500Demo.ps1 -Demo 23 -Action VerifyCleanup
```

Ejecuta los comandos por separado. Incluso si Cleanup falla, intenta RestoreFree si el registro demuestra que P2 pertenece al lab y no afectará a otros servidores. Si RestoreFree se bloquea porque el plan cambió o hay otros servidores, revisa el portal con el responsable y no fuerces la reversión. RestoreFree no elimina VM/discos. No borres manualmente el registro privado antes del cierre.

## Errores frecuentes

- **Free / prueba 0:** Si hay saldo y aprobación, EnableP2; en caso contrario no crear VM ni contratar plan.
- **P2 ya estaba activo:** Solo adoptar si tú lo habilitaste para el lab desde Free; si era un plan anterior o de terceros no se adopta ni restaura.
- **No se pudo habilitar P2 / error de CLI:** Inspect; si abandonas y el registro existe, RestoreFree; no quitar límite de gasto ni activar otros planes.
- **VMSizeNotAvailable / quota / Trusted Launch no compatible:** Revisa restricciones y cuota East US 2. No desplegar tamaño mayor sin calcular costo ni bajar la protección; Cleanup y RestoreFree si abandonas.
- **No hay clave SSH:** ssh-keygen -t ed25519, elegir una ruta existente esperada por el script y proteger clave privada. No sobrescribir clave preexistente.
- **Error REST JIT / ubicación / política:** Verifica P2 y permisos; alternativa portal con grupo exclusivo, TCP 22, /32 y máximo 5 min. No abrir Any. Si no admite límites, documenta y limpia.
- **IP flow Deny durante solicitud:** Revisar origen, regla, estado de solicitud y expiración; repetir lectura. No recrear regla manual para simular JIT.
- **Network Watcher no disponible:** Revisar región y permisos. No se eliminará Network Watcher compartido.
- **RG no desaparece o P2 sigue activo:** Resume RestoreFree de inmediato si es propio y no afecta otros recursos; revisa bloqueo del RG, luego VerifyCleanup. Cost Management puede tener retardo.

## Referencias oficiales

- [JIT / portal y API](https://learn.microsoft.com/azure/defender-for-cloud/just-in-time-access-usage)
- [CLI para planes Defender](https://learn.microsoft.com/cli/azure/security/pricing)
- [JIT REST API](https://learn.microsoft.com/rest/api/defenderforcloud-composite/jit-network-access-policies)
- [Trusted Launch](https://learn.microsoft.com/azure/virtual-machines/trusted-launch-portal)
- [Precios de Defender](https://azure.microsoft.com/pricing/details/defender-for-cloud/)
- [Facturación de servidores](https://learn.microsoft.com/azure/defender-for-cloud/faq-defender-for-servers)

Material docente preparado y revisado estáticamente; no ejecución integral en Azure. Registra valores observados y limitaciones.
