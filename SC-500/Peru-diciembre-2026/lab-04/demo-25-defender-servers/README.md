# Demo 25 · Defender for Servers: planes y vulnerabilidades

**TENANT AZURE** · PPT 07, diapositivas 23–34 · 20 min + latencia de evaluación.

![Arquitectura](../../arquitecturas/demo-25.svg)

[Índice del demo](index.html) · [Guía de clase](../README.md)

## Problema → solución

Una VM puede tener vulnerabilidades, exposición y telemetría insuficiente aunque esté encendida.

Comparar P1/P2, comprobar cobertura real y priorizar recomendaciones de vulnerabilidades según riesgo.

**Analogía:** Un inventario médico no equivale a un diagnóstico; revisamos cobertura, síntomas y evidencia.

**Requisitos:** Acceso Security Reader o superior, suscripción Azure autorizada. VM del Demo 23 obligatoria para validar cobertura individual; no borrarla hasta acabar este demo. Hallazgos dependen de plan, cobertura, permisos y latencia de evaluación.

**Costos:** Solo lectura desde CLI/portal y reutiliza la VM de Demo 23. No se crea otro servidor ni se activa otro plan. Agentless puede tardar un ciclo diario; no mantener recursos facturables únicamente por esperar resultados. Finaliza con Cleanup, RestoreFree y VerifyCleanup del Demo 23.

## Antes de ejecutar

Abre PowerShell 7; se utiliza el archivo privado de perfiles, no el tenant MCT.

```powershell
Set-Location C:\clases\training-delivery\SC-500\Peru-diciembre-2026
.\Connect-SC500AzureProfile.ps1
.\Test-DemoRequisitos.ps1
```

Las acciones de escritura piden -Apply y confirmación; el portal no ejecuta automáticamente los pasos manuales. Si el saldo o el alcance no son adecuados, detenerse. Se usa el perfil privado, no se guarda en GitHub ningún ID, UPN, saldo o credencial.

## Pasos

### 1. Comprobar Plan 2 y extensión agentless

Este demo usa la VM de Demo 23, sin desplegar otra. No cambia el plan. Explica diferencias Free, P1 y P2; P2 incluye JIT y capacidades agentless según configuración.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 25 -Action Inspect
```

**Portal:** Defender for Cloud → Environment settings → suscripción → Defender plans → Servers → Settings. Verifica Agentless scanning y cobertura.

**Evidencia:** Standard/P2 y estado real de extensiones; si no está activo, vuelve a Demo 23.

### 2. Verificar el plan efectivo de la VM

Consulta la configuración del plan para el ID ARM exacto de vm-sc500-jit. Una suscripción P2 no garantiza que la VM individual esté cubierta, ni que un sensor esté conectado.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 25 -Action VerifyCoverage
```

**Portal:** Defender for Cloud → Inventory → filtrar grupo Demo 23 y vm-sc500-jit. Revisar cobertura, recomendación de integración MDE y estado de agente si aparece.

**Evidencia:** Configuración efectiva Standard/P2, estado de cobertura visible. Si API 403 o no hay datos, revisar portal, sin ampliar permisos a ciegas.

### 3. Revisar evaluaciones reales de seguridad

Lista evaluaciones de Defender, filtradas a VM de Demo 23. Defender no garantiza hallazgos inmediatos; agentless se ejecuta en un ciclo diario. La VM es privada y no tiene salida pública expresamente creada; MDE puede requerir conectividad adicional. No desplegar NAT Gateway ni provocar vulnerabilidades.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 25 -Action Validate
```

**Portal:** Defender for Cloud → Recommendations → filtrar recurso vm-sc500-jit; abrir recomendación de vulnerabilidades si existe y revisar CVE, exposición y remediation steps. Inventory → seleccionar VM → Recommendations.

**Evidencia:** Healthy / Unhealthy / NotApplicable si hay evaluaciones. Sin filas significa pendiente o sin datos devueltos, no “cero vulnerabilidades”.

### 4. Interpretar y priorizar: cobertura ≠ hallazgos ≠ alerta

Si no hay resultados de escaneo, usa caso hipotético claramente identificado: servidor expuesto con parche crítico (prioridad alta), servidor privado con parche moderado, servidor sin visibilidad. Compara severidad, exposición, impacto y responsable. No generar malware ni modificar producción.

**Portal:** Recommendations → affected resources / remediation; Security alerts → distinguir detección de recomendaciones de postura. No aplicar remediación automática.

**Evidencia:** Explicación del riesgo y acción propuesta, evidencias reales si existen o caso ficticio marcado.

### 5. Volver al cierre de Demo 23

No dejes la VM activa para esperar sin necesidad. No necesitas una segunda VM. Regresa al Demo 23, pasos 10–12: Cleanup, RestoreFree, VerifyCleanup.

[Volver al paso 10 del Demo 23](../demo-23-jit-vm/index.html#step-10).

**Portal:** Resource groups y Defender plans del mismo TENANT AZURE.

**Evidencia:** Finaliza el ciclo y verifica cargos. Si abortas en cualquier punto aplica el cierre de Demo 23.

## Cierre de emergencia

Si falla cualquier paso o debes terminar, ejecuta desde la raíz (mismo perfil Azure):

```powershell
.\Invoke-SC500Demo.ps1 -Demo 23 -Action Cleanup -Apply
.\Invoke-SC500Demo.ps1 -Demo 23 -Action RestoreFree -Apply
.\Invoke-SC500Demo.ps1 -Demo 23 -Action VerifyCleanup
```

Ejecuta los comandos por separado. Incluso si Cleanup falla, intenta RestoreFree si el registro demuestra que P2 pertenece al lab y no afectará a otros servidores. Si RestoreFree se bloquea porque el plan cambió o hay otros servidores, revisa el portal con el responsable y no fuerces la reversión. RestoreFree no elimina VM/discos. No borres manualmente el registro privado antes del cierre.

## Errores frecuentes

- **No hay P2:** Volver a Demo 23 EnableP2 si hay autorización; no contratar otro plan.
- **No existe VM de Demo 23:** No crear otra en Demo 25; volver a Prepare del 23.
- **No hay assessments:** Revisar plan, cobertura, permisos y latencia; comprobar resultados reales, no cero vulnerabilidades.
- **403 / falta de permisos:** Solicita Security Reader en el alcance autorizado; no asignar roles amplios automáticamente.
- **Sensor no conectado:** VM sin salida pública dedicada; no agregar NAT o IP pública para forzar telemetría. Evaluar agentless y documentar.

## Referencias oficiales

- [Defender for Servers](https://learn.microsoft.com/azure/defender-for-cloud/defender-for-servers-overview)
- [Escaneo agentless](https://learn.microsoft.com/azure/defender-for-cloud/enable-vulnerability-assessment-agentless)
- [Plan efectivo de recurso](https://learn.microsoft.com/rest/api/defenderforcloud/pricings/get)
- [CLI de evaluaciones](https://learn.microsoft.com/cli/azure/security/assessment)

Material docente preparado y revisado estáticamente; no ejecución integral en Azure. Registra valores observados y limitaciones.
