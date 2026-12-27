# SC-500 · Demo 03 — Conditional Access y What If

Clase 1 · 14 dic 2026 · duración estimada 35 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** Exigir MFA sin bloquear a toda la empresa por error.
- **Solución:** Evaluar una política Report-only limitada a un usuario.
- **Analogía:** Un simulacro de evacuación no cierra todavía las puertas.
- **Arquitectura:** Usuario test → CA Report-only → What If → Sign-in logs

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
$tenant = Read-Host 'Tenant ID MCT (GUID)'
$admin = Read-Host 'UPN de la cuenta MCT'
$testUser = Read-Host 'UPN de usuario test distinto al admin (si corresponde)'
& .\Test-MCTTenant.ps1 -TenantId $tenant -ExpectedAccount $admin
```

**Perfil MCT:** No aplicar políticas a All users ni al administrador; conservar Report-only y probar con usuario independiente.


## 1. Consultar políticas y estados

**Qué y por qué:** Leer configuración actual antes de tocarla.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 03 -Action Inspect -TenantId $tenant -ExpectedAccount $admin
```

**Ruta gráfica:** Entra → Protection → Conditional Access → Policies.

**Resultado esperado:** enabledForReportingButNotEnforced = Report-only; enabled = On; disabled = Off.

## 2. Crear o revisar política aislada

**Qué y por qué:** Solo el usuario explícito de práctica; nunca All users. Deja Report-only.

**Ruta gráfica:** Entra → Conditional Access → Policies → New policy; Users: usuario test; Target resources: Microsoft Azure Management si existe acceso test; alternativamente una aplicación M365 de práctica explícita; Grant: Require MFA; Report-only. Si ya existe, inspeccionar sin modificar política ajena.

**Resultado esperado:** Nombre único SC500-PE-MFA, target explícito de prueba y Require MFA; verificar exclusiones antes de guardar.

## 3. Comparar What If y prueba real

**Qué y por qué:** What If predice condiciones; no ejecuta MFA. Comparar incluido y excluido.

**Ruta gráfica:** What If → usuario, recurso, ubicación/plataforma representativa → What If. Inicia sesión en InPrivate como test; revisar Sign-in logs → Report-only.

**Resultado esperado:** La política aplica solo al usuario y recurso objetivo; registrar resultado.

## 4. Inspeccionar auditoría

**Qué y por qué:** Diferenciar resultado de CA y éxito de inicio de sesión.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 03 -Action Validate -TenantId $tenant -ExpectedAccount $admin -TestUser $testUser
```

**Ruta gráfica:** Entra → Monitoring & health → Sign-in logs → Conditional Access / Report-only.

**Resultado esperado:** Eventos y resultados por política cuando permisos/ingestión lo permiten.

## 5. Enforcement opcional y restaurar

**Qué y por qué:** Solo si la cuenta test y el método MFA están preparados y tienes autorización; no bloquear administradores.

**Ruta gráfica:** Entra → política exacta → estado; registra el Object ID y retira la política de demo si fue creada. No tocar políticas existentes.

**Resultado esperado:** Para Report-only no hay enforcement; On requeriría MFA al usuario test. Restablecer Report-only o quitar exclusivamente la política creada.

## Errores y corrección

- **403 Graph**: Faltan permisos delegados o rol; usar portal autorizado, no elevar sin aprobación.
- **No hay datos**: La ingesta puede tardar; confirma usuario, aplicación, rango y estado.
- **What If dice no aplica**: Revisar usuario, target, exclusiones; no equivale a cumplimiento.

## Fuente oficial
- [Conditional Access (MFA) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-03-conditional-access/README.md)
