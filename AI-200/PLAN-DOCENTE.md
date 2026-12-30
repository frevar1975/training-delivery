# AI-200 — Plan docente propuesto

Fuente oficial fijada: https://github.com/MicrosoftLearning/mslearn-azure-ai/tree/863fa727a990956d7504c996c551f70c32c108f2. Nivel 300 de los labs. Duración nominal total: 845 min (14 h 05 min).
No hay PPT, fecha, centro ni horas diarias confirmadas. Los minutos son de ejecución oficial, no incluyen aprovisionamiento, pausas ni explicación. Ajustar luego a los slides reales.

## Secuencia sugerida por jornada

### Jornada 1: Contenedores y aplicaciones (7 labs, 210 min nominales)

| Demo | Problema práctico | Solución / demostración | Min | Evidencia |
|---|---|---|---:|---|
| [01](demos/demo-01.html) | Equipo de IA publica una API de inferencia en un registro privado. | Construir y versionar imágenes con ACR Tasks | 30 | Digest e historial de las dos versiones; ejecución y protección de la etiqueta (sin revelar credenciales). |
| [02](demos/demo-02.html) | Una API de documentos debe ejecutarse sin una contraseña de registro. | Publicar contenedor en App Service con identidad administrada | 30 | API responde; identidad administrada y AcrPull; logs de ejecución. |
| [03](demos/demo-03.html) | Una API de chat invoca un servidor local Phi-3 sin exponer un segundo endpoint. | API de IA con sidecar de modelo local | 30 | Respuesta de inferencia y logs del sidecar; comunicación local y volumen verificados. |
| [04](demos/demo-04.html) | Un backend necesita ingress y un pull seguro de imágenes. | Desplegar API en Azure Container Apps | 30 | Respuesta HTTP y revisión saludable; secretos no expuestos. |
| [05](demos/demo-05.html) | La API no arranca por variables o ingress mal configurados. | Diagnosticar despliegue fallido de Container Apps | 30 | Comparación del error y estado saludable después de la corrección. |
| [06](demos/demo-06.html) | Un servicio de agentes recibe picos de concurrencia. | Escalar una API con KEDA | 30 | Conteo de réplicas observado antes/durante/después y revisión con regla aplicada. |
| [07](demos/demo-07.html) | Un agente analiza datos sin ejecutar código dentro del proceso principal. | Ejecutar código IA en sesiones dinámicas aisladas | 30 | Archivo de salida recuperado, error detectado y sesión eliminada. |

**Momento sugerido:** después de explicar el concepto correspondiente; número de slide por confirmar. Preprovisionar cuando sea necesario. No cambiar el contexto sin preflight.

### Jornada 2: AKS y datos NoSQL (7 labs, 210 min nominales)

| Demo | Problema práctico | Solución / demostración | Min | Evidencia |
|---|---|---|---:|---|
| [08](demos/demo-08.html) | Una API de modelo requiere despliegue con probes y límites. | Desplegar una API de inferencia en AKS | 30 | Pods Ready, servicio operativo y respuesta del modelo. |
| [09](demos/demo-09.html) | La API necesita parámetros, secretos y persistencia de demostración. | Configurar almacenamiento y configuración en AKS | 30 | ConfigMap, Secret sin valores visibles, PVC Bound y respuesta del servicio. |
| [10](demos/demo-10.html) | Un servicio falla por selectores, arranque o readiness. | Resolver fallos de aplicaciones AKS | 30 | Estado fallido y posterior recuperación para cada caso; endpoints y pods correctos. |
| [11](demos/demo-11.html) | Un asistente recupera fragmentos de documentos empresariales. | Backend documental RAG en Cosmos DB | 30 | Documentos almacenados y fragmentos correctos recuperados; no confundir con generación LLM. |
| [12](demos/demo-12.html) | Mesa de ayuda busca tickets similares por significado. | Búsqueda semántica vectorial en Cosmos DB | 30 | Resultados ordenados por similitud y política vectorial comprobada. |
| [13](demos/demo-13.html) | El equipo necesita seleccionar entre calidad y coste de búsqueda. | Comparar índices vectoriales y RU en Cosmos DB | 30 | Tabla comparativa real de los tres índices y RU medidos. |
| [14](demos/demo-14.html) | Un asistente recuerda conversaciones y preferencias entre solicitudes. | Memoria persistente de un asistente en Cosmos DB | 30 | Contexto de nueva solicitud y preferencia persistida, sin mezclar usuarios. |

**Momento sugerido:** después de explicar el concepto correspondiente; número de slide por confirmar. Preprovisionar cuando sea necesario. No cambiar el contexto sin preflight.

### Jornada 3: Datos vectoriales y memoria (6 labs, 180 min nominales)

| Demo | Problema práctico | Solución / demostración | Min | Evidencia |
|---|---|---|---:|---|
| [15](demos/demo-15.html) | Un agente reanuda una tarea interrumpida con estado durable. | Backend de herramientas de agente con PostgreSQL | 30 | Consulta SQL y prueba de persistencia de checkpoint. |
| [16](demos/demo-16.html) | Catálogo recomienda productos basándose en similitud. | Búsqueda vectorial PostgreSQL con pgvector | 30 | Extensión habilitada, registros cargados y ranking de similitud. |
| [17](demos/demo-17.html) | El equipo compara velocidad y calidad para un catálogo vectorial. | Optimizar búsqueda con HNSW e IVFFlat | 30 | Planes de consulta, tiempos y comparación de índices con mismo conjunto. |
| [18](demos/demo-18.html) | Una API necesita cachear respuestas temporales. | Operaciones de datos y expiración en Managed Redis | 30 | Valores ficticios recuperados, TTL observado y clave de prueba eliminada. |
| [19](demos/demo-19.html) | Varios componentes reciben actualizaciones de una misma aplicación. | Publicar y suscribir eventos con Redis | 30 | Mensajes visibles en canales previstos y listener detenido. |
| [20](demos/demo-20.html) | Un catálogo recupera productos parecidos con RediSearch. | Búsqueda semántica en Managed Redis | 30 | Índice vectorial y resultados de similitud con datos ficticios. |

**Momento sugerido:** después de explicar el concepto correspondiente; número de slide por confirmar. Preprovisionar cuando sea necesario. No cambiar el contexto sin preflight.

### Jornada 4: Integración, eventos y agentes (5 labs, 150 min nominales)

| Demo | Problema práctico | Solución / demostración | Min | Evidencia |
|---|---|---|---:|---|
| [21](demos/demo-21.html) | Las solicitudes de inferencia se desacoplan del procesamiento. | Procesar mensajes de IA con Service Bus | 30 | Mensajes recibidos, dead-letter y enrutamiento por prioridad. |
| [22](demos/demo-22.html) | Un flujo de moderación separa aprobados y marcados. | Publicar y enrutar eventos con Event Grid | 30 | Eventos en el destino esperado y operación de confirmación visible. |
| [23](demos/demo-23.html) | GitHub Copilot descubre herramientas de documentos ficticios. | Servidor MCP local con Azure Functions | 25 | Herramientas descubiertas e invocadas en local con resultado ficticio. |
| [24](demos/demo-24.html) | Una aseguradora procesa reclamos con reintentos y aprobación humana. | Orquestar documentos con Durable Functions | 35 | Estados de workflows en las ramas de éxito, aprobación, timeout y compensación. |
| [25](demos/demo-25.html) | Dos responsables reciben notificaciones de investigación de incidente. | Notificar progreso de IA con Azure Web PubSub | 30 | Dos observadores reciben actualizaciones y recuperación tras desconexión. |

**Momento sugerido:** después de explicar el concepto correspondiente; número de slide por confirmar. Preprovisionar cuando sea necesario. No cambiar el contexto sin preflight.

### Jornada 5: Seguridad, monitoreo y diagnóstico (4 labs, 95 min nominales)

| Demo | Problema práctico | Solución / demostración | Min | Evidencia |
|---|---|---|---:|---|
| [26](demos/demo-26.html) | Una aplicación necesita secretos de prueba sin incrustarlos en código. | Versionar y recuperar secretos con Key Vault | 20 | Metadatos y nueva versión del secreto ficticio; valores ocultos. |
| [27](demos/demo-27.html) | Una app cambia settings por ambiente sin redeploy. | Administrar configuración y referencias a secretos | 30 | Valor no sensible actualizado y referencia resuelta sin exponer secreto. |
| [28](demos/demo-28.html) | Una API de documentos presenta latencia en una etapa. | Instrumentar aplicación con OpenTelemetry | 25 | Traza correlacionada y cuello de botella identificado; datos de prueba. |
| [29](demos/demo-29.html) | El equipo necesita detectar fallos y latencias de dependencias. | Consultar logs KQL y crear alertas | 20 | Consultas de KQL y regla de alerta; sin datos personales ni notificaciones reales. |

**Momento sugerido:** después de explicar el concepto correspondiente; número de slide por confirmar. Preprovisionar cuando sea necesario. No cambiar el contexto sin preflight.

## Preparación del instructor
- Semana 1: Lab 00 + demos 01–10. Empezar por ACR/App Service. Requiere plan compatible; practicar AKS y KEDA.
- Semana 2: demos 11–20, datos vectoriales, memoria, índices y costes.
- Semana 3: demos 21–25. Priorizar 23 y 24 locales y luego integración real.
- Semana 4: demos 26–29, seguridad, observabilidad, revisión general y ensayo de clase.

## Prácticas individuales sugeridas (40–60 min)
- Combinar demos 23 + 24 de forma selectiva: construir MCP local y demostrar una ruta de Durable Functions. Evidencia: discovery, invocación y estado de orquestación, sin credenciales.
- Demos 12 + 13 adaptadas: comparar búsqueda de tickets y un par de índices sobre mismo dataset, con tabla de RU/latencia. Preprovisionar recursos y autorizar coste.
- Demos 28 + 29 adaptadas: generar una traza, identificar cuello de botella y formular consulta KQL. Evidencia: traza y consulta.

## Rúbrica de validación
- Contexto, requisitos y coste: 20%.
- Ejecución funcional: 40%.
- Evidencia concreta y análisis de fallos: 30%.
- Limpieza y seguridad: 10%.

Estado inicial: preparado técnicamente, sin ejecutar en Azure ni en Windows. Los resultados esperados no son resultados verificados.
