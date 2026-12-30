# AI-200T00 — Centro de laboratorios MCT
Portal de preparación para Freddy Vargas. 29 laboratorios oficiales de MicrosoftLearning, 1 Lab 00, 35 SVG lógicos y plan de cinco jornadas propuesto. Patrón SC-500/AB-650. No se han ejecutado despliegues ni se han validado resultados en Azure.
## Inicio (Windows)
```powershell
cd C:\clases\training-delivery\AI-200
.\Start-AI200.cmd
```
Abre http://127.0.0.1:8520/index.html. Si el puerto está ocupado, cierra el servidor anterior o ejecuta `py -3 scripts/Serve-AI200.py --port 8521`. El servidor escucha exclusivamente en loopback y devuelve solo identificadores enmascarados. No inicia sesión ni cambia perfiles.
## Flujo por laboratorio
1. Abre Lab 00 y revisa herramientas/prerrequisitos.
2. Selecciona una demo; revisa el tenant requerido y diagrama.
3. Ejecuta `Test-AI200Environment.ps1 -Lab NN` desde esta carpeta, donde NN es el identificador. Usa `-Connect` solo para autenticar explícitamente en el perfil autorizado. En los labs 23 y 24 el preflight no necesita Azure.
4. Para 28 starters con ZIP, primero prueba `Get-AI200Lab.ps1 -Lab NN -WhatIf`, luego ejecuta sin WhatIf para descargar/extractar a Documentos\AI-200-labs\demo-NN. El script verifica tamaño y Git blob SHA contra la revisión fijada. El lab 23 se crea desde VS Code. No se sobreescribe trabajo existente.
5. Completa los pasos en español y los comandos originales en el portal. Ajusta grupo exclusivo y región y valida coste/roles antes de `azdeploy.py`. No vuelvas a iniciar sesión genérica si ya verificaste el perfil. NO ejecutes scripts de despliegue de forma desatendida.
6. Marca la evidencia real en el portal; se guarda localmente en el navegador. El estado "validada" se justifica con una nota, no equivale a una validación automatizada.
7. Verifica y limpia recursos exclusivos. Si una guía omite limpieza, inspecciona Resource Groups/Cost Management, elimina solo RG de prueba autorizado. Presupuestos no bloquean gasto.
## Estructura
- `index.html`: índice, filtros, visor y perfiles.
- `demos/`: guía docente en español y guía oficial completa en inglés con copiar bloque.
- `arquitecturas/`: diagramas descargables, más galería `arquitecturas.html`.
- `fuente-oficial/`: los Markdown originales sin cambios y el archivo LICENSE MIT.
- `config/PERFILES.md`: perfiles compartidos con SC-500.
- `data/labs.json`: inventario, duración, URL anclada y SHA Git de los ZIP.
- `PLAN-DOCENTE.md`: secuencia y preparación; PPT/fechas/horarios pendientes.
- `Test-AI200Environment.ps1` / `Get-AI200Lab.ps1`: inspección y descarga sin despliegue.
## Fuente y licencia
MicrosoftLearning/mslearn-azure-ai — revisión [`863fa727a990956d7504c996c551f70c32c108f2`](https://github.com/MicrosoftLearning/mslearn-azure-ai/commit/863fa727a990956d7504c996c551f70c32c108f2) (9 dic 2026). [MIT de Microsoft](fuente-oficial/LICENSE), copyright notice conservado. Los ZIP y código terminado continúan en GitHub de Microsoft; no se duplican binarios. La vista HTML adapta únicamente las URL de descarga a esta revisión y rutas relativas a Microsoft Learn. El Markdown oficial se conserva intacto. Las traducciones de recorridos, SVG y plan fueron preparados para este curso.
## Estado
- Estado inicial de cada demo: preparada, sin ejecutar; no certifica funcionalidad de servicios Azure.
- Verificar licencia/acceso GitHub Copilot, región, SKUs/ACR Tasks, cuotas, costos y roles de cada lab.
- Material PPT, fechas, horas y centro aún no confirmados; no se asignaron números falsos de slides.
- No guardar contraseñas/tokens/UPN reales en el portal, notas, scripts o Git. Los perfiles existentes se leen, no se reemplazan.
