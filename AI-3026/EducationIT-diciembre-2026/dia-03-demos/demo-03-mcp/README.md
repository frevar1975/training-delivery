# AI-3026 · Demo 03 · Permisos MCP con Microsoft Learn

**Objetivo en 8 minutos.** Comparar la aprobación automática del laboratorio con la decisión de una persona. El agente busca documentación y propone comandos. La aplicación no ejecuta esos comandos.

## Preparación en Windows

Abre PowerShell en esta carpeta. Usa Python 3.11 o posterior con Tkinter y Azure CLI. Si ya tienes el entorno del laboratorio activo y las dependencias instaladas, puedes reutilizarlo y omitir la instalación.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
if (!(Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
```

Completa PROJECT_ENDPOINT con el endpoint del proyecto Foundry y MODEL_DEPLOYMENT_NAME con el nombre del despliegue. Puedes copiar tu .env del laboratorio. Mantenlo fuera de Git. Usa una cuenta con permisos para crear y eliminar versiones de agentes en ese proyecto.

```powershell
az login
az account show --query name
python agent_gui.py
```

## Guion de clase

1. **Minutos 0–2.** Deja desmarcado «Ensayo local». Lee la pregunta y pulsa **Enviar pregunta**. Pregunta al grupo qué información saldrá hacia Microsoft Learn.
2. **Minutos 2–4.** Cuando diga «Permiso pendiente», muestra al final del panel izquierdo el nombre de la herramienta, el servidor y los argumentos. El panel derecho puede estar vacío mientras espera. Revisa cada consulta antes de pulsar **Aprobar**. Puede haber varias solicitudes, cada una con cinco minutos de espera.
3. **Minutos 4–6.** Compara el extracto de la herramienta con la respuesta del panel derecho. Pide a un alumno que identifique la fuente y explique si se creó algún recurso de Container Apps.
4. **Minutos 6–8.** Envía otra pregunta. «Consulta Microsoft Learn mediante MCP y compara la identidad del sistema con la asignada por el usuario». Pulsa **Rechazar**. Comprueba si hubo una llamada posterior y qué informó el agente. El rechazo afecta a esa solicitud. Una respuesta escrita por sí sola no demuestra que se consultó la documentación.

## Comparación con el ejercicio de consola

Ejecuta `python agent.py` desde esta carpeta. Esta adaptación importa la lógica de agent_gui.py y aprueba automáticamente las solicitudes del servidor configurado. Conserva ambos archivos juntos. En las dos versiones require_approval="always" solicita una decisión. La diferencia está en quién la toma. Usa la aprobación automática solo para este ejercicio controlado.

## Ensayo y solución de problemas

- Sin conexión, marca **Ensayo local** antes de enviar. Usa un ejemplo fijo y no consume Azure.
- Si vence el permiso, espera a que finalice y vuelve a enviar la pregunta.
- Si falla la conexión, revisa la cuenta, el endpoint, el despliegue y los permisos del proyecto.
- Espera el mensaje de limpieza antes de cerrar. Cada ejecución real intenta eliminar su versión temporal. Si cierras la ventana antes, revisa DemoMCP- en Foundry. La conversación no se elimina explícitamente. Las consultas reales pueden generar consumo.

[Ejercicio original de Microsoft Learning](https://microsoftlearning.github.io/mslearn-ai-agents/Instructions/Exercises/03-mcp-integration.html)
