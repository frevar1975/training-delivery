# Perfiles privados AI-200
AI-200 **no** crea otro archivo de tenants. Reutiliza el perfil privado de SC-500 en `%LOCALAPPDATA%\SC500-Peru\profiles.json` (Linux: `~/.config/SC500-Peru/profiles.json`). No incluyas ese archivo en Git.
| Perfil | Uso |
|---|---|
| TENANT AZURE | Demos 01–22 y 25–29; verificación obligatoria de cuenta, tenant y suscripción. |
| TENANT COPILOT MCT (nuevo) | Solo consulta; no despliegues Azure aquí. GitHub Copilot es independiente. |
| TENANT ANTIGUO (AB-650) | Solo consulta. |
| LOCAL | Demos 23 y 24; no requiere suscripción Azure. |
El selector del índice muestra el perfil enmascarado. No autentica ni permite usar un tenant diferente al requerido por cada ejercicio.
Para configurar perfiles desde cero, sigue [los perfiles SC-500](../../SC-500/Peru-diciembre-2026/PERFILES.md) ejecutando sus scripts desde su carpeta. No reinicialices si ya existen.
```powershell
cd C:\clases\training-delivery\AI-200
.\Test-AI200Environment.ps1 -Lab 01
# Si necesitas login autorizado:
.\Test-AI200Environment.ps1 -Lab 01 -Connect
```
Verifica la cuenta y los permisos de cada servicio. Si el perfil falta, no se usa un fallback de tenant.
