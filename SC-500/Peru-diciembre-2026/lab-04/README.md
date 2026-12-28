# Clase 4 · Seguridad de red y servidores (PPT 06 y 07)

28 dic 2026 · 19:30–22:30 Perú. Se conserva la planificación previa de clases 1–5; clases 6–8 son propuesta a confirmar según diapositivas. Prepara recursos antes de clase y selecciona los demos según el tiempo disponible.

## Abrir el índice

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Start-SC500.cmd
```

## Arquitectura de la clase

![Mapa de la clase 4](../arquitecturas/lab-04.svg)

[Ampliar mapa](../arquitecturas/lab-04.svg) · [Ver diagramas individuales](../arquitecturas.html#clase-04).

## Entornos de esta clase
- **Azure actual:** demos 12, 23, 24, 25, 26. CLI y suscripción verificada.
- El tenant anterior AB-650 queda conservado. [Matriz completa](../ENTORNOS.md).

## Demos
- [12 — Red: hub-spoke, ASG, NSG, Private Link y Network Watcher](demo-12-network-security/index.html) · 65 min · [README](demo-12-network-security/README.md) · **Suscripción Azure actual**

## PPT 07 · Seguridad para servidores y máquinas virtuales

Los siguientes cuatro demos complementan el Demo 12. Prioridad: JIT + Defender for Servers, más Arc y cifrado si hay tiempo. El tiempo de aprovisionamiento y propagación no está incluido en las estimaciones; prepara con antelación. Si no hay P2 o servidor externo, mostrar la arquitectura y la inspección, sin contratar planes ni afirmar que se ejecutó la práctica.

- [23 — Just-in-Time (JIT) y Trusted Launch](demo-23-jit-vm/index.html) · 25 min · PPT 07 diapositivas 3–14 y 40–42 · [README](demo-23-jit-vm/README.md) · **TENANT AZURE**
- [24 — Azure Arc para servidores híbridos](demo-24-azure-arc/index.html) · 20 min · PPT 07 diapositivas 15–22 · [README](demo-24-azure-arc/README.md) · **TENANT AZURE**
- [25 — Defender for Servers: planes y vulnerabilidades](demo-25-defender-servers/index.html) · 20 min · PPT 07 diapositivas 23–34 · [README](demo-25-defender-servers/README.md) · **TENANT AZURE**
- [26 — Cifrado de discos: PMK, CMK y Trusted Launch](demo-26-disk-encryption/index.html) · 30 min · PPT 07 diapositivas 35–42 · [README](demo-26-disk-encryption/README.md) · **TENANT AZURE**

**Orden recomendado en clase:** Demo 12 (red) → 23 (JIT/Trusted Launch) → 25 (Defender, antes de borrar la VM del 23) → 24 (Arc si servidor externo prealistado) → 26 (PMK vs CMK si prealistado). Los cuatro suman alrededor de 95 min; si faltan recursos o tiempo, dejar 24/26 como práctica posterior. No crear otra VM para 25.

## Práctica individual
Elige un demo, identifica el riesgo empresarial y el control, reproduce una validación en el entorno aprobado o documenta limitaciones, compara antes/después y entrega evidencia sin secretos. Retira únicamente objetos creados para la práctica.
