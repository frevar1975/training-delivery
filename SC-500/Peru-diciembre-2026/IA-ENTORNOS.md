# SC-500 Perú — Validación de entornos para Inteligencia Artificial

Revisión de requisitos y laboratorios oficiales: diciembre de 2026. **La etiqueta IA no define el tenant. Lo define el producto que aloja y protege la carga.** No se ha verificado acceso real a funcionalidades ni suscripciones adicionales al ejecutar esta revisión.

## Decisión por demo

| Demo | Entorno | Justificación / evidencia previa a la clase |
|---|---|---|
| 13 — Purview DSPM para IA | TENANT COPILOT MCT (MCT) | Microsoft 365 E5 y Copilot asignados a los usuarios de prueba; verificar portal, auditoría, permisos y señales reales. Usar SharePoint y documentos ficticios del mismo tenant. |
| 15 — AI Gateway y Foundry | Suscripción Azure actual | Requiere recurso Foundry, modelo desplegado y gateway/APIM de Azure, permisos y cuota. Copilot M365 no los reemplaza. |
| 16 — Defender for Cloud para IA | Suscripción Azure actual | Defender for AI Services protege cargas Foundry de la suscripción Azure. Revisar protección y hallazgos disponibles, sin habilitar planes de pago automáticamente. |
| 17 — AKS, ACR y Defender for Containers | Suscripción Azure actual | Son infraestructura y protección de Azure; evitar aprovisionar recursos costosos sin autorización. |
| 19 — Defender CSPM | Suscripción Azure actual | La postura cloud se revisa sobre recursos de Azure; capacidades avanzadas dependen del plan. Defender XDR de M365 no sustituye CSPM. |
| 20 — Agent ID, Copilot Studio y Defender XDR | TENANT COPILOT MCT (MCT), adaptación M365 | Aprovechar agente existente (o habilitado mediante las capacidades incluidas) en el entorno Power Platform actual, inventario e identidades, conectores y permisos. CA específica para agentes exige Agent 365 con licencia base elegible o E7. E5 + Copilot no prueba esa licencia. El laboratorio oficial también incluye preparación de agente Foundry: para esa ruta completa se necesita suscripción Azure autorizada y directorio compatible o entorno preaprovisionado. No conectar identidades de dos tenants por defecto. |
| 21 — Sentinel | Suscripción Azure actual | Requiere suscripción y workspace Log Analytics. El portal Defender puede ser la experiencia gráfica, pero no sustituye los recursos Azure. No conectar XDR de otro tenant sin arquitectura y autorización específicas. |
| 22 — Security Copilot | TENANT COPILOT MCT (MCT), condicionado | E5/E7 elegible puede tener capacidad incluida y aprovisionada automáticamente; comprobar Default Security Copilot Capacity y permisos/acceso real en el portal. El beneficio MCT temporal no confirma inclusión, ni se debe adquirir capacidad de pago. |
| 11 — Azure SQL con datos de IA | Suscripción Azure actual | Aunque los datos sean de IA, SQL, auditoría y Private Link son recursos Azure. |

## Qué hacer antes de enseñar

1. **TENANT COPILOT MCT**: comprueba en Purview que se abre DSPM y que la auditoría está disponible. Usa el usuario de prueba licenciado para consultar contenido sintético.
2. **TENANT COPILOT MCT**: en Copilot Studio utiliza el entorno existente, no uno adicional. Comprueba si Entra Agent ID muestra una identidad real y si las funciones Agent 365/CA están disponibles y autorizadas. Si faltan, evidencia conceptual o entorno preaprovisionado. No inventes identidades ni señales.
3. **TENANT COPILOT MCT**: abre Security Copilot y verifica el workspace y capacidad incluida; si solo aparece aprovisionamiento facturable, no lo ejecutes.
4. **Azure actual**: verifica la suscripción y los recursos/planes de IA existentes. Si posteriormente se confirma una suscripción Azure autorizada dentro del MCT, se puede reevaluar la ruta Foundry allí, pero la licencia de Microsoft 365 Copilot por sí sola no proporciona esa suscripción ni cuota. No trasladar suscripciones.
5. Si abres el portal Azure con el directorio del MCT, revisa **Subscriptions** en ese directorio (solo lectura). Una suscripción que no está autorizada para docencia no se usa. Que no aparezca en la caché de Azure CLI no prueba que no exista.

## Fuentes oficiales

- [Índice oficial de ejercicios SC-500](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Purview DSPM para IA: requisitos](https://learn.microsoft.com/en-us/purview/ai-microsoft-purview-considerations)
- [AI Gateway y Foundry: requisitos](https://learn.microsoft.com/en-us/azure/ai-gateway/quickstart-create-ai-gateway)
- [Defender for AI Services: requisitos](https://learn.microsoft.com/en-us/azure/defender-for-cloud/ai-onboarding)
- [Defender CSPM: requisitos y planes](https://learn.microsoft.com/en-us/azure/defender-for-cloud/tutorial-enable-cspm-plan)
- [Lab oficial Agent ID, incluida preparación Foundry](https://microsoftlearning.github.io/mslearn-sec-identity/Instructions/Labs/Supplemental_Lab-3B-Secure-Entra-AgentID.html)
- [Conditional Access para agentes: licenciamiento](https://learn.microsoft.com/en-us/entra/identity/conditional-access/agent-id)
- [Copilot Studio: capacidades incluidas y límites de licenciamiento](https://learn.microsoft.com/en-us/microsoft-copilot-studio/billing-licensing)
- [Sentinel: prerrequisitos](https://learn.microsoft.com/en-us/azure/sentinel/prerequisites)
- [Security Copilot: inclusión E5/E7](https://learn.microsoft.com/en-us/copilot/security/security-copilot-inclusion)
- [Security Copilot: aprovisionamiento automático para tenants habilitados](https://learn.microsoft.com/en-us/copilot/security/auto-provisioning-security-copilot)
- [Lab oficial Security Copilot (capacidad y workspace)](https://microsoftlearning.github.io/mslearn-sec-identity/Instructions/Labs/Supplemental_Lab-4F-Configure-Security-Copilot.html)

Se conserva la distribución de 6 demos MCT + Lab 00 y 16 demos Azure. Esta revisión no confirma capacidad/Agent 365 del beneficio ni aprovisiona recursos.
