# Validación inicial · 30 dic 2026

## Comprobado en entorno de desarrollo
- Inventario de 29 laboratorios / 845 min; 28 ZIP enlazados y con tamaño y Git blob SHA de la revisión oficial. Lab 23 no tiene ZIP.
- 32 archivos HTML y 35 SVG: parseados; vínculos locales verificados, 29 tarjetas y 30 páginas de práctica.
- Los 29 Markdown originales y tres archivos de referencia (LICENSE, readme, lab-requirements) coinciden 32/32 con Git blob SHA de Microsoft.
- JavaScript: comprobación sintáctica con Node.
- Python servidor: comprobación sintáctica y prueba de HTTP 200 en índice, demo MCP, SVG, JS y endpoint de perfiles. Prueba con perfiles ficticios confirma enmascaramiento y rechazo de Host ajeno (HTTP 403).

## Pendiente de validación real
- El navegador de pruebas del entorno no tenía ejecutable Chromium operativo; falta comprobación visual/funcional de filtros, visor, fullscreen, botones de copia y responsive en Windows.
- No había PowerShell en el entorno de compilación: scripts Windows pendientes de prueba en PowerShell 7.
- No se descargaron ni ejecutaron los ZIP ni se crearon recursos Azure. No se confirman licencias, cuota, SKU, roles ni coste.
- Cotejar números de diapositiva con el PPT del curso y fijar horario, centro y edición.
- Cada estado inicial es «Preparada · sin ejecutar». Documentar evidencia verificable por laboratorio antes de marcar validado.
