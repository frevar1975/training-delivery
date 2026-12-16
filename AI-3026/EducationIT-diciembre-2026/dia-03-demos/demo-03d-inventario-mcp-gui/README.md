# AI-3026 · Demo 03D · Inventario con MCP local

En Windows, con Python 3.12 o 3.13, abrí **Iniciar.bat**. El primer inicio descarga las dependencias. El cliente abre el servidor por STDIO y consulta las existencias y las ventas semanales.

1. Pulsá **Actualizar datos** y revisá las dos llamadas en el registro MCP.
2. Pulsá **Aplicar reglas sin Azure**. Con los datos de ejemplo, tres productos requieren reposición y dos se recomiendan para liquidación.
3. Para comparar con el agente, seguí la [configuración de Foundry](LEEME.txt), elegí **Recomendaciones** y pulsá **Enviar a Foundry**.

El cliente ejecuta las herramientas locales que solicita el agente. La consulta a Foundry puede generar costos.
