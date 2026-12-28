# SC-500 · Demo 04 — App Registration y JWT

Clase 1 · 14 dic 2026 · duración estimada 25 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** Registrar app single-tenant en el nuevo MCT; usar su Tenant ID y Client ID de esa app en Python, nunca los de Azure/AB-650.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Una app confunde ID token con autorización de API.
- **Solución:** Inspeccionar identidad, audiencia, consentimiento y claims sin exponer tokens.
- **Analogía:** La identificación acredita quién eres; la entrada autoriza una actividad.
- **Arquitectura:** App registration → Token de identidad → Audiencia / claims → API autorizada

![Arquitectura de práctica — App Registration y JWT](../../arquitecturas/demo-04.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-04.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Python 3, msal, cuenta de práctica. Device code solo si CA lo permite.

**Costo y alcance:** Sin secretos ni recursos Azure. Solo tenant MCT de laboratorio; no requiere suscripción Azure. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-01\demo-04-app-registration-jwt\index.html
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

**Perfil MCT:** Usa exactamente el nombre sc500-demo04-jwt para que Inspect encuentre el objeto. No autorices permisos amplios ni muestres tokens.


## 1. Listar aplicaciones de prueba

**Qué y por qué:** Detectar duplicados sin registrar ni solicitar consentimiento.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 04 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Ruta gráfica:** Entra → App registrations → All applications.

**Resultado esperado:** Aplicaciones con nombre de demo, ID y audiencia.

## 2. Registrar cliente público de laboratorio

**Qué y por qué:** Single tenant; sin client secret. Permiso delegado User.Read solo si está autorizado.

**Ruta gráfica:** Entra → App registrations → New registration → Single tenant → Authentication → Allow public client flows; API permissions → Graph User.Read delegado.

**Resultado esperado:** Client ID, tenant ID y public client habilitado; ningún secreto.

## 3. Ejecutar Python en local

**Qué y por qué:** Solo dispositivo y cuenta de práctica, no mostrar código de dispositivo en una grabación.

**Ejecutar exclusivamente en PowerShell 7 local (con el perfil MCT inicializado)**

```powershell
Set-Location .\demo-04-app-registration-jwt
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:TENANT_ID = $tenantMct
$env:APP_ID = Read-Host 'Client ID de la aplicación de laboratorio'
.\.venv\Scripts\python.exe demo_jwt.py
```

**Ruta gráfica:** Si el flujo bloqueado, explica la política sin desactivarla.

**Resultado esperado:** Claims seleccionados del ID token; decodificación no valida firma.

## 4. Validar y retirar registro

**Qué y por qué:** Comparar aud, iss, exp; ID token no sirve para llamar a Graph.

**Ruta gráfica:** Entra → App registrations → app exacta → Delete; revisar Enterprise applications. No borrar apps existentes.

**Resultado esperado:** Se retira exclusivamente aplicación creada en la práctica y sus permisos.

## Errores y corrección

- **AADSTS / Device code bloqueado**: No desactivar CA; usar ejemplo sintético de claims.
- **Consent required**: Solicitar autorización mediante el flujo institucional; no agregar permisos amplios.
- **Token no es JWT visible**: No depender del formato de tokens para APIs ajenas.

## Fuente oficial
- [Conditional Access y App Registration – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-04-app-registration-jwt/README.md)
