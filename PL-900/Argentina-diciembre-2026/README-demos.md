# PL-900 · Demos docentes · EducaciónIT Argentina
Plan confirmado: reanudar en la diapositiva 68 de 132. Clase 3: 29/12/2026; clase 4: 05/01/2027. Ambas 18:00–20:00 Bolivia / 19:00–21:00 Argentina.

## Inicio local (Windows PowerShell)
```powershell
Set-Location C:\clases\pl900-demos
git fetch origin pl900-demos-clases-3-4
git switch --detach FETCH_HEAD
Set-Location .\PL-900\Argentina-diciembre-2026
python -m http.server 8090
```
Mantén abierta la ventana del servidor. En otra ventana: `Start-Process 'http://localhost:8090/index.html#demo-03-05'` (o `#docentes` para el índice). Si el puerto 8090 ya está en uso, detén el servidor anterior con Ctrl+C antes de reiniciar. Esta ruta usa la rama del PR mientras esté pendiente de integración.
También se puede abrir index.html localmente; se recomienda HTTP para la función de copiar y descargar.

## Antes de impartir
1. Selecciona perfil (tenant del curso, M365 antiguo o Copilot MCT). Introduce dominio y entorno; comprueba manualmente la sesión de los portales.
2. Para la demo 03-04, descarga datos/Mercaderia_PL900.xlsx (20 productos) e importa una sola vez; sigue el recorrido Canvas y Model-driven en el índice. La demo 03-05 reutiliza la mercadería: Actualizar → StockActual ≤ StockMinimo → Outlook; no requiere otra tabla. La demo 03-06 utiliza un flujo instantáneo con tres entradas, aprobación y Outlook; no requiere tabla adicional. La 03-07 reutiliza la mercadería con Recurrence → Enumerar filas (20) → Crear tabla HTML → Outlook. Solo para el lab individual prepara una tabla de solicitudes propia con el CSV disponible en datos/. No sobreescribas aplicaciones de alumnos.
3. Verifica licencias, roles, conectores, buzón de prueba. Prueba ambas ramas de alerta y prepara el conocimiento del agente con tiempo.
4. Prepara las aprobaciones y comprueba que los datos de entrada sean tokens dinámicos; responde o cancela las solicitudes de prueba. Desactiva la programación recurrente al finalizar el reporte.
5. Utiliza únicamente datos ficticios; sin nombres de alumnos, tokens, correos reales o credenciales. El progreso es local al navegador.

El índice original y los labs oficiales 0–4 se conservan. Las microdemos se integran en los bloques de teoría de la clase 3. El laboratorio de 35 min y el de 50 min de clase 4 son ejercicios individuales por sector. Demos opcionales: aprobación, reporte diario y herramienta del agente; no se contabilizan en el timing principal. Alternativa clase 3 para demostrar tres tipos de flujos: 19:25–19:40 aprobación, 19:40–19:50 reporte y 19:50–20:00 recapitulación; el lab de 35 min pasa a práctica autónoma. Copilot en Power Apps queda opcional, sujeto a disponibilidad.
Los diagramas son originales y explicativos; no reproducen capturas de Microsoft. Los portales pueden cambiar de interfaz. El material debe verificarse en el tenant real antes de la sesión. El 29/12/2026 el docente recibió en Outlook una alerta M014, stock 5 y mínimo 8, tras seguir la demo 03-05 en Labs con diseñador clásico. La rama negativa (15/8) y el historial siguen pendientes de confirmar. Para 03-06 llegó el correo de aprobación, con ejecución En espera y marcadores de entrada literales: corregir tokens dinámicos y comprobar respuesta final. Para 03-07 el docente comunicó que terminó la demo; falta verificar el correo y el historial de forma independiente. No se ejecutaron flujos ni agentes desde el repositorio.
