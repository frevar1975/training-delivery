# PL-900 · Centro de laboratorios · EducaciónIT Argentina

Interfaz operativa con el mismo layout de SC-500: índice agrupado por clase, filtros, arquitectura, perfil de tenant, navegación por pasos, botones Copiar, checklists persistentes y resultados.

## Actualizar y abrir en Windows PowerShell

```powershell
Set-Location C:\clases\pl900-demos
git fetch origin pl900-demos-clases-3-4
git switch --detach FETCH_HEAD
Set-Location .\PL-900\Argentina-diciembre-2026
python -m http.server 8090
```

Mantén el servidor abierto. En otra ventana:

```powershell
Start-Process 'http://localhost:8090/index.html'
```

Si el puerto está ocupado, detén el servidor anterior con Ctrl+C. La rama del PR debe utilizarse hasta que se integre a main. Para ir directamente a una demo, añade `#demo-03-05`, `#demo-03-06` o `#demo-03-07` a la URL.

## Accesos

- `#docentes`: índice único. Las clases 1–2 conservan los ejercicios prácticos anteriores; las clases 3–4 contienen las demos docentes, prácticas y labs individuales.
- `#arquitecturas` para ver y ampliar los diagramas.
- `#official`: labs oficiales 0–4, con guías de Microsoft y checklists.
- `#config`: selecciona y configura el tenant del curso, M365 antiguo o Copilot MCT. Nada autentica automáticamente.

## Antes de ejecutar

1. Confirma la cuenta, la licencia, los conectores y el entorno. Guarda únicamente dominio y entorno de prueba en el navegador.
2. Reutiliza el Excel de mercadería de la demo 03-04 para 03-05 (alerta automatizada) y 03-07 (recurrencia diaria). La 03-06 recibe entradas manuales y no necesita crear tablas.
3. Usa datos ficticios y buzón de prueba. No modifiques permisos o políticas en entornos compartidos. Desactiva el flujo programado al terminar.
4. Valida lo pendiente según cada ficha: 03-05 rama negativa e historial; 03-06 tokens dinámicos y respuesta final; 03-07 recepción del correo e historial.
5. Para el lab individual utiliza la tabla de solicitudes con sufijo propio y el CSV disponible.

Los pasos se guardan en el almacenamiento local del navegador. Se conservan las claves de progreso de las versiones anteriores. El sitio no contiene contraseñas, tokens ni datos de alumnos. La teoría y evaluación fueron retiradas del portal operativo; se mantienen las guías oficiales y los pasos prácticos.
