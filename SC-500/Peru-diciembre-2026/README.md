# SC-500 Perú · Centro de laboratorios

22 demostraciones docentes sobre ocho clases; 13 demos existentes adaptados al formato AB-650 y nueve complementarios para cubrir los 16 ejercicios del índice oficial de Microsoft. Las adaptaciones no sustituyen un laboratorio preaprovisionado ni garantizan disponibilidad de licencias, SKU o funciones.

## Abrir (Windows PowerShell 7)

```powershell
cd C:\clases\training-delivery
git pull --ff-only origin main
cd .\SC-500\Peru-diciembre-2026
.\Start-SC500.cmd
```

Si no tienes Python, abre `Invoke-Item .\index.html`; la persistencia entre páginas puede variar para file://. Configura tenant ID (GUID), subscription ID, dominio, región y UPN de prueba una vez en el índice servido. No se guardan contraseñas ni tokens. Para obtener IDs, inicia sesión en una consola aparte: `az login`, espera el prompt, `az account show -o table`.

Validación sintáctica sin Azure: `pwsh -NoProfile -File .\Test-LabScripts.ps1`. Si el puerto 8500 ya está en uso, cierra la ejecución anterior de Start-SC500.cmd antes de iniciar.

**Seguridad:** los scripts verifican tenant y suscripción, detienen errores de CLI, no crean grupos hasta acciones de escritura confirmadas y solo limpian grupos con la etiqueta específica de la demo. Nunca uses producción. Los pasos manuales requieren anotación de los IDs exactos y restauración explícita. Los planes Defender, capacity de Security Copilot, APIM, Firewall y contenedores preaprovisionados no se activan/provisionan automáticamente. Los ejercicios exclusivamente de M365 pueden realizarse por portal sin suscripción Azure; los scripts comunes Azure CLI requieren un contexto Azure verificable. El demo 13 incluye una alternativa PnP separada. Ningún resultado en Azure ha sido certificado en esta entrega; valida cuota, licencia, permisos, API y propagación.

## Plan de clases

- [Clase 1: Identidad y acceso](lab-01/README.md) · 14 dic 2026
- [Clase 2: Secretos y gobierno](lab-02/README.md) · 16 dic 2026
- [Clase 3: Seguridad de datos](lab-03/README.md) · 21 dic 2026
- [Clase 4: Seguridad de red](lab-04/README.md) · 28 dic 2026
- [Clase 5: Riesgos de datos para IA](lab-05/README.md) · 4 ene 2027
- [Clase 6: Foundry y contenedores](lab-06/README.md) · 6 ene 2027 · propuesta
- [Clase 7: Aplicaciones, postura y agentes](lab-07/README.md) · 11 ene 2027 · propuesta
- [Clase 8: Sentinel y Security Copilot](lab-08/README.md) · 13 ene 2027 · propuesta

## Matriz de cobertura oficial (16 ejercicios)

| Ejercicio oficial | Adaptación docente |
|---|---|
| PIM | [Demo 14](lab-01/demo-14-pim/index.html) |
| Key Vault | [Demo 02](lab-01/demo-02-managed-identity/index.html), [Demo 05](lab-02/demo-05-key-vault/index.html), [Demo 06](lab-02/demo-06-key-vault-managed-identity/index.html), [Demo 07](lab-02/demo-07-key-vault-soft-delete/index.html) |
| Azure Policy y RBAC | [Demo 01](lab-01/demo-01-azure-rbac/index.html), [Demo 08](lab-02/demo-08-azure-policy-audit-deny/index.html), [Demo 09](lab-02/demo-09-resource-locks/index.html) |
| Secure Storage | [Demo 10](lab-03/demo-10-azure-storage/index.html) |
| SQL Database | [Demo 11](lab-03/demo-11-azure-sql/index.html) |
| Network Security Controls | [Demo 12](lab-04/demo-12-network-security/index.html) |
| AI Gateway / Foundry | [Demo 15](lab-06/demo-15-foundry-ai-gateway/index.html) |
| Defender AI | [Demo 16](lab-06/demo-16-defender-ai/index.html) |
| AKS y Defender for Containers | [Demo 17](lab-06/demo-17-aks-containers/index.html) |
| App Services / APIM | [Demo 18](lab-07/demo-18-appservice-apim/index.html) |
| Defender CSPM | [Demo 19](lab-07/demo-19-defender-cspm/index.html) |
| Conditional Access / MFA | [Demo 03](lab-01/demo-03-conditional-access/index.html), [Demo 04](lab-01/demo-04-app-registration-jwt/index.html) |
| Purview IA | [Demo 13](lab-05/demo-13-purview-dspm/index.html) |
| Entra Agent Identities | [Demo 20](lab-07/demo-20-entra-agent-id/index.html) |
| Sentinel | [Demo 21](lab-08/demo-21-sentinel/index.html) |
| Security Copilot | [Demo 22](lab-08/demo-22-security-copilot/index.html) |

## Referencias
- [Ejercicios oficiales](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Guía de estudio SC-500](https://learn.microsoft.com/credentials/certifications/resources/study-guides/sc-500)
- [Índice anterior sin cambios de contenido](indice-anterior.html)

## Correcciones incorporadas
- El login se ejecuta aparte; scripts rechazan contexto distinto del configurado.
- RBAC 403, firewall y errores de roles se distinguen; una denegación inesperada detiene el paso.
- SQL Query Editor acepta solamente SQL; KQL usa column_ifexists y consulta previa de esquema.
- Private Endpoint revisa recursos existentes, DNS zone group y conexión Approved.
- La limpieza es explícita y limita alcance; la protección de purga no se habilita automáticamente.
- Telemetría, costos y licencias se etiquetan como dependencias, no resultados garantizados.
