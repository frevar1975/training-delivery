# SC-500 · Demo 22 — Microsoft Security Copilot: investigación con evidencia

Clase 8 · 13 ene 2027 · propuesta · duración estimada 40 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** Security Copilot en el nuevo MCT solo si hay acceso/capacidad incluida y datos de ese tenant. No asumir acceso a Sentinel de la suscripción Azure ni vincular datos entre directorios. No contratar SCU.

[Matriz de entornos y configuración](../../ENTORNOS.md) · [Revalidación IA](../../IA-ENTORNOS.md).

## Problema → solución
- **Problema:** El analista necesita resumir señales sin inventar hechos.
- **Solución:** Configurar acceso, plugins y prompts fundamentados, verificar evidencia.
- **Analogía:** Un copiloto propone la ruta; el analista verifica las fuentes antes de actuar.
- **Arquitectura:** Usuario SOC → Security Copilot → Plugins Microsoft → Evidencia y decisión humana

![Arquitectura de práctica — Security Copilot: investigación fundamentada](../../arquitecturas/demo-22.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-22.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
**Revalidación de IA:** el [lab oficial](https://microsoftlearning.github.io/mslearn-sec-identity/Instructions/Labs/Supplemental_Lab-4F-Configure-Security-Copilot.html) contempla aprovisionar capacidad. En el MCT aprovechamos la variante de capacidad incluida, solo si el tenant está habilitado y tiene Default Security Copilot Capacity/workspace. Microsoft aprovisiona automáticamente esa capacidad en tenants E5/E7 habilitados; nuestra licencia MCT temporal no certifica el acceso. [Inclusión E5/E7](https://learn.microsoft.com/en-us/copilot/security/security-copilot-inclusion). Si solo aparece aprovisionamiento de pago, detenerse o usar entorno preaprovisionado.

Capacidad provisionada y licencias Security Copilot, rol autorizado, plugins y datos autorizados. No crear capacidad de pago sin autorización.

**Costo y alcance:** El MCT no aprovisiona capacidad de pago desde esta demo. La modalidad incluida puede estar aprovisionada automáticamente si el tenant está habilitado; no comprar SCU ni usar una suscripción Azure ajena. No elijas dos rutas de escritura para el mismo recurso.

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
$tenantMct = Read-Host 'Tenant ID MCT (GUID)'
$adminMct = Read-Host 'UPN de la cuenta MCT'
$testUserMct = Read-Host 'UPN de usuario de prueba MCT distinto al admin (si corresponde)'
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Perfil MCT:** Clientes elegibles E5/E7 pueden recibir capacidad incluida; el tenant MCT temporal puede no estar habilitado. No contratar SCU ni crear capacidad de pago.


## 1. Verificar licencias y capacidad incluida

**Qué y por qué:** Consulta SKU y planes del MCT; abre Security Copilot para comprobar capacidad incluida y acceso real al workspace.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 22 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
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

**Resultado esperado:** Respuesta fundamentada o indica que no tiene datos; comprobar fuente Defender XDR del MCT; Sentinel solo si está disponible y autorizado en ese mismo contexto, no el workspace separado de Demo 21.

## 4. Comparar hipótesis y acción

**Qué y por qué:** Pedir recomendaciones de investigación, no remediación automática.

**Ruta gráfica:** Security Copilot → seguimiento: "Distingue lo confirmado y lo hipotético. Propón tres verificaciones de solo lectura y explica qué evidencia resolvería cada duda."

**Resultado esperado:** Hipótesis separadas de hechos, revisar permisos y evidencias en portal antes de decisiones.

## 5. Cerrar sesión y comprobar costos

**Qué y por qué:** Quitar roles/plugins solamente si se añadieron para la demo; retirar capacidad solo si se creó específicamente y hay autorización.

**Ruta gráfica:** Owner settings / Workspaces → Usage. Si hay capacidad de pago preexistente autorizada, revisar su suscripción específica sin cambiar de tenant ni aprovisionar recursos.

**Resultado esperado:** Evidencia guardada sin datos sensibles; facturación y permisos revisados.

## Errores y corrección

- **No hay capacidad**: Usar entorno preaprovisionado o caso manual; no provisionar facturación automáticamente.
- **Plugin no disponible / 403**: Revisar acceso y permiso a datos de origen, no elevar sin aprobación.
- **Respuesta sin citas**: Confirmar en sistema origen; marcar como no verificado.

## Fuente oficial
- [Configure and Use Microsoft Security Copilot – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
