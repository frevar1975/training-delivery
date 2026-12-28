# SC-500 Perú · Centro de laboratorios

26 demostraciones docentes sobre ocho clases y el [Lab 00 de preparación MCT](lab-00/index.html); 13 demos existentes adaptados al formato AB-650 y nueve complementarios para cubrir los 16 ejercicios del índice oficial de Microsoft, más cuatro prácticas complementarias de PPT 07 (seguridad de servidores). Las adaptaciones no sustituyen un laboratorio preaprovisionado ni garantizan disponibilidad de licencias, SKU o funciones.

## Diagramas de arquitectura para presentar en clase

[Galería de arquitecturas](arquitecturas.html): 27 diagramas individuales (Lab 00 + 26 demos) y ocho mapas por clase. Cada demo incluye la arquitectura antes de los pasos, con límites de directorio, flujos, controles, evidencias y acceso al SVG ampliable. Los diagramas son originales, inspirados en las recomendaciones del [Azure Architecture Center](https://learn.microsoft.com/azure/well-architected/architect-role/design-diagrams), no diagramas oficiales de Microsoft ni topologías confirmadas en el tenant. Los pictogramas son genéricos. Las líneas condicionales identifican funciones o integraciones que no se garantizan.

Regeneración opcional (Python 3.9+): `python scripts/Build-SC500Architectures.py`. Los SVG ya están incluidos; no es necesario generarlos para abrir el índice.

## Arquitectura obligatoria de trabajo

- **TENANT COPILOT MCT (nuevo):** 03, 04, 13, 14, 20, 22 y Lab 00. CA, PIM, App Registration, Purview, Microsoft 365 Copilot, Defender XDR, Agent ID, Copilot Studio y Security Copilot según disponibilidad. Solo Graph/portales M365; sin suscripción Azure.
- **TENANT AZURE:** 01, 02, 05–12, 15–19, 21 y 23–26. Azure CLI/ARM, recursos y costos de la suscripción del tercer directorio independiente.
- **TENANT ANTIGUO (AB-650):** conservar configuraciones existentes. No migrar, no reutilizar sus UPN ni entornos en MCT. No conectar XDR/Sentinel ni mover datos entre directorios sin un diseño autorizado.

Consulta [ENTORNOS.md](ENTORNOS.md) para la matriz de los 26 demos, inicio de sesión y validación. El perfil de cada demo es fijo y se lee automáticamente del archivo privado.

## Perfiles privados (configuración una sola vez)

Usa [PERFILES.md](PERFILES.md). El archivo %LOCALAPPDATA%\SC500-Peru\profiles.json queda fuera del repositorio y contiene los tres perfiles con sus alias compatibles. El índice muestra **TENANT COPILOT MCT**, **TENANT ANTIGUO (AB-650)** y **TENANT AZURE** con GUID enmascarado; los comandos leen automáticamente los valores reales. El antiguo queda solo para consulta independiente. Los 20 demos Azure usan su suscripción guardada y los seis demos MCT más Lab 00 usan el beneficio nuevo. Si falta Azure o coincide con otro perfil, se bloquea la ejecución. Guarda el contexto Azure una vez con Set-SC500AzureProfile.ps1 y conéctate después con Connect-SC500AzureProfile.ps1.

## IA: qué utilizar en cada tenant

[Revisión de los demos IA y requisitos oficiales](IA-ENTORNOS.md). Copilot empresarial, seguridad de datos y agentes M365 se aprovechan en el nuevo MCT; Foundry, Gateway, Defender for Cloud y Sentinel requieren Azure. No sustituir un servicio por otro ni vincular tenants para suplir licencias.

## Abrir (Windows PowerShell 7)

```powershell
cd C:\clases\training-delivery
git pull --ff-only origin main
cd .\SC-500\Peru-diciembre-2026
.\Start-SC500.cmd
```

**PowerShell 7:** los bloques dinámicos del índice detectan Windows PowerShell 5.1. Si es necesario, abren `pwsh.exe` con `-NoExit` y ejecutan el paso, dejando la nueva sesión abierta. Si ya estás en PowerShell 7, ejecutan el paso en esa misma sesión para conservar Graph. Si el comando no se encuentra, instala o abre PowerShell 7. Los comandos manuales del README requieren abrir `pwsh -NoProfile` primero y comprobar `$PSVersionTable.PSVersion`.

Si el selector no puede leer el archivo privado aunque exista, ejecuta `.\Restart-SC500Server.ps1` y recarga el navegador. Esto reinicia únicamente un servidor Python de esta carpeta que pueda identificarse con certeza. En otra consola puedes comprobarlo con `Invoke-RestMethod 'http://127.0.0.1:8500/__sc500/status'`.

Si no tienes Python, abre `Invoke-Item .\index.html`; la persistencia entre páginas puede variar para file://. Con Python se usan los tres perfiles privados; la alternativa manual sin servidor no reutiliza ni escribe el archivo local. No se guardan contraseñas ni tokens. Para IDs de Azure, usa `az login` y luego `az account show -o table` en una consola aparte. Para MCT, copia el GUID en Entra Overview y usa el Lab 00, sin Azure CLI.

Validación sintáctica sin Azure: `pwsh -NoProfile -File .\Test-LabScripts.ps1`. Si el puerto 8500 ya está en uso, cierra la ejecución anterior de Start-SC500.cmd antes de iniciar.

**Seguridad:** los scripts verifican tenant y suscripción, detienen errores de CLI, no crean grupos hasta acciones de escritura confirmadas y solo limpian grupos con la etiqueta específica de la demo. Nunca uses producción. Los pasos manuales requieren anotación de los IDs exactos y restauración explícita. Los planes Defender, capacity de Security Copilot, APIM, Firewall y contenedores preaprovisionados no se activan/provisionan automáticamente. Excepción explícita y confirmada por el operador: Demo 23 habilita temporalmente P2 en una suscripción de práctica sin otros servidores visibles y registra reversión a Free; Demo 25 reutiliza esa VM. Los demos 03, 04, 13, 14, 20 y 22 usan el perfil MCT: Graph delegado de solo lectura, cuenta y tenant verificados, sin suscripción Azure. Los 20 restantes conservan el ejecutor Azure CLI y su contexto verificable. El demo 13 incluye una alternativa PnP separada. Ningún resultado en Azure ha sido certificado en esta entrega; valida cuota, licencia, permisos, API y propagación.

## Lab 00 — Tenant MCT y perfiles
- [Preparación MCT](lab-00/index.html) · [README](lab-00/README.md)
- Validador: `Test-MCTTenant.ps1` (solo lectura; sin activar servicios ni asignar licencias). El selector de entorno y los botones de copia usan perfiles independientes.
- Demo 03 CA; 04 App Registration; 13 Purview; 14 PIM; 20 Agent ID; 22 Security Copilot. El ejecutor `Invoke-SC500MCT.ps1` no utiliza Azure CLI.
- Mantener el entorno Power Platform que ya existe. Agent 365 / Agent ID CA y Security Copilot requieren revisar licencia/acceso real; no contratar capacidad pagada.
- Los scripts de PowerShell preparados requieren validación en tu tenant. No almacenar datos del tenant en Git ni contraseñas en la UI.

## Plan de clases

- [Clase 1: Identidad y acceso](lab-01/README.md) · 14 dic 2026
- [Clase 2: Secretos y gobierno](lab-02/README.md) · 16 dic 2026
- [Clase 3: Seguridad de datos](lab-03/README.md) · 21 dic 2026
- [Clase 4: Seguridad de red y servidores (PPT 06–07)](lab-04/README.md) · 28 dic 2026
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

## PPT 07 · Seguridad de servidores y máquinas virtuales (Módulo 4.1)

- [Demo 23 · Just-in-Time (JIT) y Trusted Launch](lab-04/demo-23-jit-vm/index.html) · TENANT AZURE · 40 min + aprovisionamiento · diapositivas 3–14 y 40–42.
- [Demo 24 · Azure Arc para servidores híbridos](lab-04/demo-24-azure-arc/index.html) · TENANT AZURE · 20 min · diapositivas 15–22.
- [Demo 25 · Defender for Servers: planes y vulnerabilidades](lab-04/demo-25-defender-servers/index.html) · TENANT AZURE · 20 min · diapositivas 23–34.
- [Demo 26 · Cifrado de discos: PMK, CMK y Trusted Launch](lab-04/demo-26-disk-encryption/index.html) · TENANT AZURE · 30 min · diapositivas 35–42.

**Secuencia PPT 07:** [Demo 23 pasos 1–8](lab-04/demo-23-jit-vm/index.html) → [Demo 25](lab-04/demo-25-defender-servers/index.html) → [cierre Demo 23 pasos 10–12](lab-04/demo-23-jit-vm/index.html#step-10) → Arc y discos independientes. No crear una segunda VM para Defender.
