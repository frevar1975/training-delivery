# AI-103 · Microsoft Foundry · LAB-MCT-CREACION

Portal complementario MCT, en español. Primera entrega: 19 laboratorios indexados, 23 diagramas (19 individuales, 4 consolidados), LAB 00 y LAB 01 preparados para prueba; otros 17 planificados y pendientes. No se ha ejecutado en Azure.

## Iniciar en Windows

```powershell
cd C:\clases\training-delivery\AI-103
pwsh -NoLogo
.\Initialize-AI103Environment.ps1 -WhatIf
.\Initialize-AI103Environment.ps1
.\Test-AI103Environment.ps1
.\Start-AI103.cmd
```

Portal: http://127.0.0.1:8513/index.html

El instalador funciona también desde Windows PowerShell 5.1; instala requisitos faltantes vía WinGet y SDK en un venv privado %LOCALAPPDATA%\AI103-MCT\venv. No crea recursos Azure. -WhatIf y -CheckOnly no instalan; -Connect solicita autenticación explícita. La instalación puede necesitar elevación, internet y una terminal nueva. -Strict devuelve error si hay pendientes/manuales (incluidos requisitos que dependen del alumno); por defecto informa sin abortar por faltantes. No se instala automáticamente una versión .NET no determinada; se sigue la solicitud de Toolkit. Python 3.13 es la versión de referencia del lab oficial. Las versiones resueltas del SDK se registran fuera del repo. No existe lock universal todavía; repetir pruebas si cambian dependencias.

El launcher utiliza Python disponible y sirve solo en 127.0.0.1. No publicar en internet. Inicia con el Lab 00; luego Lab 01, que crea el proyecto desde Foundry con revisión de costo explícita y usa Test-AI103Project.ps1 para consultar solo lectura. No despliega modelos en Lab 01.

## Fuente y límites

- [Curso AI-103](https://learn.microsoft.com/es-es/training/courses/ai-103t00)
- [Guía del examen](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/ai-103)
- [Lab Explorer](https://microsoftlearning.github.io/lab-explorer/)
- [Preparación de proyecto oficial](https://github.com/MicrosoftLearning/mslearn-ai-studio/blob/main/Instructions/Exercises/01-Explore-ai-studio.md)
- [SDK Foundry nuevo](https://learn.microsoft.com/azure/foundry/how-to/develop/sdk-overview)
- [Quickstart recursos](https://learn.microsoft.com/en-us/azure/foundry/tutorials/quickstart-create-foundry-resources)

Las instrucciones son adaptaciones originales MCT. LAB 01 no equivale a todo el ejercicio oficial; despliegue del modelo se prepara en Lab 02. Clases, duración y slides pendientes de confirmar con entrega real. No hay datos de clientes reales, roles otorgados ni secretos. Los estados se registran localmente y no certifican resultados Azure por sí solos.

Ver [plan docente](PLAN-DOCENTE.md), [perfiles](config/PERFILES.md) y [validación](VALIDACION.md).
