# SC-500 · Demo 14 — Privileged Identity Management: acceso Just-in-Time

Clase 1 · 14 dic 2026 · duración estimada 35 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** PIM para roles de directorio Entra en el MCT (no PIM de recursos Azure). Antes de asignar, comprobar roles directos e indirectos del usuario.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Un operador conserva un rol privilegiado las 24 horas.
- **Solución:** Convertir una asignación de laboratorio en elegible, activar y verificar vencimiento.
- **Analogía:** Recibir una llave durante una ventana autorizada, devolverla al terminar.
- **Arquitectura:** Usuario de prueba → PIM eligible → Activación MFA / aprobación → Expiración / auditoría

![Arquitectura de práctica — PIM: acceso privilegiado Just-in-Time](../../arquitecturas/demo-14.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-14.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Entra ID P2 o Identity Governance; Privileged Role Administrator autorizado; usuario test, no cuentas de emergencia ni administrativas reales.

**Costo y alcance:** Licencia P2/Identity Governance; no recursos Azure. Solo tenant MCT de laboratorio; no requiere suscripción Azure. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-01\demo-14-pim\index.html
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

**Perfil MCT:** Nunca usar la cuenta administrativa ni de emergencia como test. Valida herencia y asignaciones en PIM antes de activar.


## 1. Identificar usuario y asignaciones activas

**Qué y por qué:** No cambiar roles existentes; leer usuario y contexto.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 14 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct -TestUser $testUserMct
```

**Ruta gráfica:** Entra → Roles and administrators / PIM → My roles, Assignments.

**Resultado esperado:** Usuario de prueba distinto al instructor, sin privilegios administrativos permanentes.

## 2. Crear asignación elegible y settings

**Qué y por qué:** Escoger rol lector poco privilegiado del laboratorio; política de activación de duración corta, MFA y justificación. No editar configuración global de rol en tenant compartido.

**Ruta gráfica:** Entra → ID Governance → Privileged Identity Management → Microsoft Entra roles → Assignments → Add assignments → Eligible, usuario exacto; Roles → Settings solo si tenant exclusivo.

**Resultado esperado:** Eligible, no Active permanente; configuración de activación registrada.

## 3. Activar como usuario test

**Qué y por qué:** Cambiar a InPrivate, solicitar activación con justificación ficticia y aprobación si configurada.

**Ruta gráfica:** PIM → My roles → Eligible assignments → Activate.

**Resultado esperado:** Active temporal con inicio/fin, sin necesidad de rol permanente.

## 4. Validar expiración y auditoría

**Qué y por qué:** Comprobar activación y después desactivar o esperar.

**Ruta gráfica:** PIM → Audit history; usuario test → My roles → Active assignments → Deactivate.

**Resultado esperado:** Historial con usuario, rol y razón; rol deja de estar activo al expirar.

## 5. Retirar asignación de práctica

**Qué y por qué:** Eliminar solo asignación elegible que acabas de crear. Restaurar configuración de rol si se cambió y existe respaldo.

**Ruta gráfica:** PIM → Assignments → Eligible → seleccionar ID exacto → Remove.

**Resultado esperado:** Sin asignación nueva ni privilegios residuales.

## Errores y corrección

- **PIM no aparece**: Licencia/rol insuficiente. Utiliza entorno preaprovisionado o caso de análisis, no acceso permanente.
- **Activación Pending**: Verifica proceso de aprobación y usuario aprobador.
- **Permiso no inmediato**: Esperar propagación y renovar sesión.

## Fuente oficial
- [Configure Privileged Identity Management – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
