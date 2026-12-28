# SC-500 · Demo 03 — Conditional Access y What If

Clase 1 · 14 dic 2026 · duración estimada 35 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** Crear SC500-PE-MFA en modo Report-only, incluir solo usuario principal de prueba MCT, excluir administrador y cuentas de emergencia; usuario de comparación fuera del alcance. Target: Office 365. No cambiar la política existente.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Exigir MFA sin bloquear a toda la empresa por error.
- **Solución:** Evaluar una política Report-only limitada a un usuario.
- **Analogía:** Un simulacro de evacuación no cierra todavía las puertas.
- **Arquitectura:** Usuario test → CA Report-only → What If → Sign-in logs

![Arquitectura de práctica — Conditional Access: probar antes de aplicar](../../arquitecturas/demo-03.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-03.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Entra ID P1/P2, lector de políticas/registro o administrador CA; cuenta test sin roles administrativos ni de emergencia.

**Costo y alcance:** Licencias Entra; sin recursos Azure. Solo tenant MCT de laboratorio; no requiere suscripción Azure. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-01\demo-03-conditional-access\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Completa el [Lab 00](../../lab-00/index.html) y usa la cuenta administrativa del beneficio MCT. No se requiere Azure CLI ni suscripción. Los permisos que solicita Graph son de lectura; si tu tenant pide consentimiento, revísalo y acéptalo solo si está autorizado.

```powershell
$tenantMct = Read-Host 'Tenant ID MCT (GUID)'
$adminMct = Read-Host 'UPN de la cuenta MCT'
$testUserMct = Read-Host 'UPN de usuario de prueba MCT distinto al admin (si corresponde)'
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Perfil MCT:** No aplicar políticas a All users ni al administrador; conservar Report-only y probar con usuario independiente.


## 1. Consultar políticas y estados

**Qué y por qué:** Leer configuración actual antes de tocarla.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 03 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Ruta gráfica:** Entra → Protection → Conditional Access → Policies.

**Resultado esperado:** enabledForReportingButNotEnforced = Report-only; enabled = On; disabled = Off.

## 2. Crear o revisar política aislada

**Qué y por qué:** Solo el usuario explícito de práctica; nunca All users. Deja Report-only.

**Ruta gráfica:** Entra → Conditional Access → Policies → New policy; Users: incluir solo usuario principal MCT; excluir administrador y cuentas de emergencia; Target resources: Office 365; Grant: Require MFA; Report-only. El usuario de comparación queda fuera del alcance. Si ya existe, inspeccionar sin modificar política ajena.

**Resultado esperado:** Nombre único SC500-PE-MFA, target explícito de prueba y Require MFA; verificar exclusiones antes de guardar.

## 3. Comparar What If y prueba real

**Qué y por qué:** What If predice condiciones; no ejecuta MFA. Comparar incluido y excluido.

**Ruta gráfica:** What If → usuario, recurso, ubicación/plataforma representativa → What If. Inicia sesión en ventanas InPrivate separadas como usuario principal y usuario de comparación en Office 365; revisar Sign-in logs → Report-only. La política de demo no exige MFA en este estado; otras políticas sí pueden exigirlo.

**Resultado esperado:** La política aplica solo al usuario y recurso objetivo; registrar resultado.

## 4. Inspeccionar auditoría

**Qué y por qué:** Diferenciar resultado de CA y éxito de inicio de sesión.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 03 -Action Validate -TenantId $tenantMct -ExpectedAccount $adminMct -TestUser $testUserMct
```

**Ruta gráfica:** Entra → Monitoring & health → Sign-in logs → Conditional Access / Report-only.

**Resultado esperado:** Eventos y resultados por política cuando permisos/ingestión lo permiten.

Para comparar ambos usuarios repite Validate con el UPN de comparación. La ausencia de MFA o eventos no demuestra ausencia de una política.

## 5. Restaurar (sin activar On)

**Qué y por qué:** Mantén Report-only durante el laboratorio; no actives On ni modifiques políticas ajenas.

**Ruta gráfica:** Entra → política exacta → estado; registra el Object ID y retira la política de demo si fue creada. No tocar políticas existentes.

**Resultado esperado:** Para Report-only no hay enforcement; On requeriría MFA al usuario test. Restablecer Report-only o quitar exclusivamente la política creada.

## Errores y corrección

- **403 Graph**: Faltan permisos delegados o rol; usar portal autorizado, no elevar sin aprobación.
- **No hay datos**: La ingesta puede tardar; confirma usuario, aplicación, rango y estado.
- **What If dice no aplica**: Revisar usuario, target, exclusiones; no equivale a cumplimiento.

## Fuente oficial
- [Conditional Access (MFA) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-03-conditional-access/README.md)
