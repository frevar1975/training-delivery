# SC-500 · Demo 22 — Microsoft Security Copilot: investigación con evidencia

Clase 8 · 13 ene 2027 · propuesta · duración estimada 40 min. Adaptación docente; pendiente de prueba integral en tenant real.

## Problema → solución
- **Problema:** El analista necesita resumir señales sin inventar hechos.
- **Solución:** Configurar acceso, plugins y prompts fundamentados, verificar evidencia.
- **Analogía:** Un copiloto propone la ruta; el analista verifica las fuentes antes de actuar.
- **Arquitectura:** Usuario SOC → Security Copilot → Plugins Microsoft → Evidencia y decisión humana

## Requisitos
Capacidad provisionada y licencias Security Copilot, rol autorizado, plugins y datos autorizados. No crear capacidad de pago sin autorización.

**Costo y alcance:** Capacidad Security Copilot puede facturar, no se provisiona automáticamente. Solo tenant MCT de laboratorio; no requiere suscripción Azure. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-08\demo-22-security-copilot\index.html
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

**Perfil MCT:** Clientes elegibles E5/E7 pueden recibir capacidad incluida; el tenant MCT temporal puede no estar habilitado. No contratar SCU ni crear capacidad de pago.


## 1. Verificar licencias y capacidad incluida

**Qué y por qué:** Consulta SKU y planes del MCT; abre Security Copilot para comprobar capacidad incluida y acceso real al workspace.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 22 -Action Inspect -TenantId $tenant -ExpectedAccount $admin
```

**Ruta gráfica:** Security Copilot → Owner settings / Usage → Default Security Copilot Capacity, si está incluida. No crear capacidad de pago.

**Resultado esperado:** Inventario de licencias mostrado; capacidad y workspace se confirman en el portal, no por Graph.

## 2. Preparar workspace y roles

**Qué y por qué:** Reusar capacidad de laboratorio; revisar capacidad/ubicación y asignar rol mínimo a usuario SOC autorizado.

**Ruta gráfica:** Security Copilot portal → Owner settings / Workspace settings → capacidad/roles; activar plugins Microsoft solo para datos autorizados.

**Resultado esperado:** Usuario puede abrir workspace; capacidad y costo confirmados.

## 3. Ejecutar prompt de incidente

**Qué y por qué:** Usar ID de incidente real del lab, pedir evidencia, fechas, entidades, fuentes y qué falta confirmar. No pegar PII ni secretos.

**Ruta gráfica:** Security Copilot → sesión nueva → prompt: "Resume el incidente de laboratorio [ID] con hechos confirmados, evidencia, entidades y preguntas abiertas. Cita fuentes y no especules."

**Resultado esperado:** Respuesta fundamentada o indica que no tiene datos; comprobar fuente Defender/Sentinel.

## 4. Comparar hipótesis y acción

**Qué y por qué:** Pedir recomendaciones de investigación, no remediación automática.

**Ruta gráfica:** Security Copilot → seguimiento: "Distingue lo confirmado y lo hipotético. Propón tres verificaciones de solo lectura y explica qué evidencia resolvería cada duda."

**Resultado esperado:** Hipótesis separadas de hechos, revisar permisos y evidencias en portal antes de decisiones.

## 5. Cerrar sesión y comprobar costos

**Qué y por qué:** Quitar roles/plugins solamente si se añadieron para la demo; retirar capacidad solo si se creó específicamente y hay autorización.

**Ruta gráfica:** Owner settings / Workspaces; Azure Portal → capacity y Cost Management.

**Resultado esperado:** Evidencia guardada sin datos sensibles; facturación y permisos revisados.

## Errores y corrección

- **No hay capacidad**: Usar entorno preaprovisionado o caso manual; no provisionar facturación automáticamente.
- **Plugin no disponible / 403**: Revisar acceso y permiso a datos de origen, no elevar sin aprobación.
- **Respuesta sin citas**: Confirmar en sistema origen; marcar como no verificado.

## Fuente oficial
- [Configure and Use Microsoft Security Copilot – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
