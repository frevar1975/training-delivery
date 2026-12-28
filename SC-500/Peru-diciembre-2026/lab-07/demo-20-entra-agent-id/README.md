# SC-500 · Demo 20 — Seguridad de identidades de agente con Entra y Defender XDR

Clase 7 · 11 ene 2027 · propuesta · duración estimada 45 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: MCT NUEVO (Copilot for MCTs).** Usa exclusivamente el directorio del beneficio, su administrador y sus usuarios de prueba; Microsoft Graph delegado + portales M365, sin suscripción Azure. Verifica Tenant ID y cuenta en Entra antes de cada paso manual. No uses el tenant anterior de AB-650.

**Aplicación a este demo:** Agent ID, Defender XDR y Copilot Studio se comprueban en el nuevo MCT; reutilizar su entorno existente. Si la licencia/función no está disponible, solo análisis.

[Matriz de entornos y configuración](../../ENTORNOS.md) · [Revalidación IA](../../IA-ENTORNOS.md).

## Problema → solución
- **Problema:** Un agente autónomo tiene permisos que exceden su tarea.
- **Solución:** Identificar Agent ID, evaluar acceso, CA de agentes y alcance del impacto.
- **Analogía:** Una credencial de robot debe tener la misma disciplina de mínimo privilegio que una humana.
- **Arquitectura:** Agente Copilot Studio → Entra Agent ID / CA → Defender XDR → Administración y protección

![Arquitectura de práctica — Seguridad de agentes: Entra Agent ID y XDR](../../arquitecturas/demo-20.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-20.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos y rutas

**Ruta MCT (preferida):** usa Copilot Studio en el entorno existente, agente de prueba autorizado y datos sintéticos. Si no existe agente con identidad visible, revisa disponibilidad de la función; no crees capacidad facturable ni otro entorno de Power Platform. El MCT debe contar con Agent 365 + licencia base elegible o E7 para aplicar CA específica de agentes; E5 y Copilot no los sustituyen.

**Ruta oficial completa:** el [lab oficial actual de Agent ID](https://microsoftlearning.github.io/mslearn-sec-identity/Instructions/Labs/Supplemental_Lab-3B-Secure-Entra-AgentID.html) incorpora preparación de agente en Microsoft Foundry con suscripción Azure. Esta adaptación MCT sin Azure no reproduce ese aprovisionamiento. Para esa preparación utiliza una suscripción autorizada asociada al directorio correcto o un entorno preaprovisionado del proveedor; no reutilices identidades del tenant Azure separado ni muevas suscripciones. [Licenciamiento CA de agentes](https://learn.microsoft.com/en-us/entra/identity/conditional-access/agent-id).

Agente preaprovisionado, licencias/feature disponibles para Agent ID y Copilot Studio, permisos explícitos. No crear políticas sobre todos los agentes.

**Costo y alcance:** Licencias y capacidades M365/Entra dependientes del tenant. La adaptación MCT no crea Azure; la preparación Foundry del lab oficial sí necesita una suscripción autorizada. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-07\demo-20-entra-agent-id\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Completa el [Lab 00](../../lab-00/index.html) y usa la cuenta administrativa del beneficio MCT. No se requiere Azure CLI ni suscripción. Los permisos que solicita Graph son de lectura; si tu tenant pide consentimiento, revísalo y acéptalo solo si está autorizado.

```powershell
$tenantMct = Read-Host 'Tenant ID MCT (GUID)'
$adminMct = Read-Host 'UPN de la cuenta MCT'
$testUserMct = Read-Host 'UPN de usuario de prueba MCT distinto al admin (si corresponde)'
& .\Test-MCTTenant.ps1 -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Perfil MCT:** Conditional Access para Agent ID requiere Agent 365 con licencias base elegibles o Microsoft 365 E7; E5 + Microsoft 365 Copilot no implica Agent 365. Sin licencia, realizar solo inspección.


## 1. Comprobar tenant e inventario de service principals

**Qué y por qué:** Un principal genérico no prueba que sea Agent ID; identificar tipo en portal.

```powershell
& .\Invoke-SC500MCT.ps1 -Demo 20 -Action Inspect -TenantId $tenantMct -ExpectedAccount $adminMct
```

**Ruta gráfica:** Entra → Agent ID / Enterprise applications (según experiencia disponible).

**Resultado esperado:** Tenant confirmado e inventario limitado, sin exponer credenciales.

## 2. Identificar un agente preaprovisionado

**Qué y por qué:** Localizar Agent identity, blueprint y agent user cuando aplique; revisar permisos y propietario.

**Ruta gráfica:** Entra → Agent ID → agente de laboratorio; Copilot Studio → agente → Settings / Channels / Security.

**Resultado esperado:** Identificadores exactos y alcance del agente; no confundir identidad con usuario interactivo.

## 3. Evaluar CA específica

**Qué y por qué:** En entorno exclusivo, política que apunta únicamente a identidad de agente o agent user test; usar Report-only si soportado.

**Ruta gráfica:** Entra → Conditional Access → New policy → seleccionar tipo de identidad y prueba exacta. Evitar All agents; no aplicar si la interfaz no admite limitar alcance.

**Resultado esperado:** Scope exacto registrado y sin afectar usuarios/otros agentes.

## 4. Analizar blast radius

**Qué y por qué:** Defender XDR puede evidenciar permisos, activos alcanzables y señales cuando la función esté disponible.

**Ruta gráfica:** Defender portal → Assets/Identities/Agent inventory o experiencia de agente disponible → investigar agente.

**Resultado esperado:** Lista de activos/permiso efectivo o pendiente por falta de señal.

## 5. Controlar y restaurar

**Qué y por qué:** En M365 admin y Copilot Studio revisar gestión y real-time protection; habilitar solo para agente test. Retirar política test tras evidencia.

**Ruta gráfica:** Microsoft 365 admin center → Agents; Copilot Studio → Security/real-time protection según disponibilidad.

**Resultado esperado:** Política y protección registradas; cambios de práctica retirados según autorización.

## Errores y corrección

- **Agent ID no aparece**: Revisar licencias, disponibilidad y provisioning; usar entorno del proveedor.
- **CA no permite scope de agente**: No sustituir por All users ni All workload identities; usar análisis de solo lectura.
- **XDR sin señales**: No afirmar detección; registrar limitación.

## Fuente oficial
- [Secure Microsoft Entra Agent Identities – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
