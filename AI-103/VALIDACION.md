# Validación · 30 de diciembre de 2026

- Inventario: 19 laboratorios; 2 preparados + 17 pendientes; 23 SVG.
- Prueba reproducible sin Azure: `python scripts/Validate-AI103.py` y `node --check assets/course.js` (Node solo para prueba técnica opcional).
- Los scripts PowerShell se diseñaron para Windows PowerShell 5.1 y PowerShell 7. No se ejecutaron en Windows ni contra Azure: validar con Freddy. No se declaran recursos aprovisionados.
- El entorno de ejecución de esta entrega no tiene binario Chromium funcional ni PowerShell; la prueba visual/interactiva en navegador y la ejecución del instalador quedan pendientes en Windows.
- Los diagramas representan flujos propuestos, no capturas reales. Las diapositivas y horarios no están confirmados.
- Primero probar el instalador en modo WhatIf y luego normal. Ejecutar Lab 01 solo tras comprobar cuenta, suscripción, región, costo y permisos. Capturar evidencia sin datos sensibles y registrar estado en el portal.
