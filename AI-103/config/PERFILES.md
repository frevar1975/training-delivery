# Perfiles privados AI-103

Se reutiliza el perfil privado de SC-500 en %LOCALAPPDATA%\SC500-Peru\profiles.json (Linux: ~/.config/SC500-Peru/profiles.json). El esquema 1 exige azure.tenantId, azure.subscriptionId, azure.admin y azure.location. No se escriben perfiles ni tokens en este repo.

- TENANT AZURE: único perfil de ejecución para AI-103. El contexto activo debe coincidir exactamente con tenant, suscripción y cuenta autorizada.
- TENANT COPILOT MCT (nuevo): consulta; no desplegar recursos Azure.
- TENANT ANTIGUO (AB-650): consulta.

El selector del portal solamente muestra perfiles enmascarados; no inicia sesión ni cambia tenant. Para configurar perfiles por primera vez, usa los scripts de SC-500 desde su carpeta; no reinicialices un perfil existente. Véase [SC-500 PERFILES.md](../../SC-500/Peru-diciembre-2026/PERFILES.md) en el repositorio.

Desde AI-103:

```powershell
.\Test-AI103Environment.ps1
# Solo si se requiere login y la cuenta está autorizada:
.\Test-AI103Environment.ps1 -Connect
```

La región configurada no certifica disponibilidad de Foundry, modelos, capacidad o coste. El portal no sirve archivos privados, ni guarda secretos. La evidencia local debe anonimizarse.
