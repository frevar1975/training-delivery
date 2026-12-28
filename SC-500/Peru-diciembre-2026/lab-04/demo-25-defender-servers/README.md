# Demo 25 · Defender for Servers: planes y vulnerabilidades

**TENANT AZURE** · PPT 07, diapositivas 23–34 · 20 min estimados (aprovisionamiento/propagación aparte).

![Arquitectura](../../arquitecturas/demo-25.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Una VM puede tener vulnerabilidades, exposición y telemetría insuficiente aunque esté encendida.

Comparar P1/P2, comprobar cobertura real y priorizar recomendaciones de vulnerabilidades según riesgo.

**Analogía:** Un inventario médico no equivale a un diagnóstico; revisamos cobertura, síntomas y evidencia.

**Requisitos:** Acceso Security Reader o superior, suscripción Azure autorizada. VM de Demo 23 opcional, recomendable no borrarla hasta acabar este demo. Hallazgos dependen de plan, cobertura, permisos y latencia de evaluación.

**Costos:** Solo lectura desde CLI y portal. No habilitar P2, MDE, agentless scanning, extensiones ni generar malware. No solicitar capacidad adicional.

## Antes de ejecutar

Abre PowerShell 7; se utiliza el archivo privado de perfiles, no el tenant MCT.

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
```

Las acciones de escritura piden -Apply y confirmación; el portal no ejecuta automáticamente los pasos manuales.

## Pasos

### 1. Identificar P1/P2 y agentless

Revisa pricingTier, subPlan y extensiones. P1 y P2 no tienen idéntica cobertura.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 25 -Action Inspect
```

**Portal:** Defender for Cloud → Environment settings → suscripción → Defender plans → Servers → Settings (solo consulta).

**Evidencia:** Plan de suscripción observado, configuración de agentless/MDE si está visible; no afirmar cobertura individual.

### 2. Revisar cobertura e inventario

Filtra la VM de Demo 23 en Inventory; verificar estado de Defender for Servers. Si no existe, no seleccionar servidores de producción.

**Portal:** Defender for Cloud → Inventory → filtro grupo/nombre VM de Demo 23. Revisar recomendaciones y cobertura.

**Evidencia:** Recurso exacto y estado; si no hay datos, anota pendiente.

### 3. Consultar evaluaciones de la VM

La CLI filtra resultados de Microsoft.Security a la VM dedicada. Diferencia Healthy, Unhealthy y NotApplicable.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 25 -Action Validate
```

**Portal:** Defender for Cloud → Recommendations → seleccionar una recomendación de la VM exacta → affected resources / evidence.

**Evidencia:** Evaluaciones si existen; cero resultados no prueba ausencia de vulnerabilidades.

### 4. Priorizar y proponer remediación

Caso de aula ficticio: A: parche crítico y VM expuesta, B: parche moderado en VM privada, C: falta de inventario. Priorizar A, luego evaluar B y resolver visibilidad C según impacto. En hallazgos reales, examina CVE, exposición, solución y fecha de reevaluación sin aplicar cambios.

**Portal:** Recommendations → abrir hallazgo de la VM si existe → remediation steps (lectura). Security alerts es detección de amenazas, no lista de CVE.

**Evidencia:** Tabla de riesgos con evidencia o caso claramente hipotético, prioridad, dueño y acción; no se cambia el tenant.

## Errores frecuentes

- **Plan Free / P1:** Mostrar comparativa P1/P2 y explicar funciones condicionales; no habilitar pago.
- **No assessments:** Verificar agente/cobertura, permisos y tiempo de evaluación; no afirmar que la máquina está segura.
- **403:** Solicitar Security Reader en el alcance aprobado; no asignar rol amplio desde demo.
- **Hallazgo sin CVE:** Puede ser recomendación de configuración, no vulnerabilidad; clasifica antes de remediar.

## Referencias Microsoft Learn

- [Defender for Servers overview](https://learn.microsoft.com/azure/defender-for-cloud/defender-for-servers-overview)
- [Evaluaciones de seguridad CLI](https://learn.microsoft.com/cli/azure/security/assessment)

No se ha ejecutado en tu suscripción. Documentar resultados reales y limitaciones; no marcar como completado lo que no se verificó.
