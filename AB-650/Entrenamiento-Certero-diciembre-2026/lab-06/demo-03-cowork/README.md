# Demo 06.03 — Copilot Cowork: acceso, capacidad y créditos

**Paso 0 — Preparación automática:** abre el [índice único](../../index.html) y usa un botón de copia de la demo. Indica la raíz local del curso; PowerShell crea las carpetas y descarga los archivos faltantes de GitHub sin sobrescribir. Para preparar todo el curso antes de ejecutar manualmente, sigue la [preparación desde cero](../../README.md#preparación-para-cada-alumno).

**30 minutos · Simulación + portal.** Material preparado; pendiente de ejecución integral en tenant.

## Problema
El piloto necesita automatizar tareas largas sin activar facturación ni dar acceso ilimitado.

## Requisitos
Sin requisitos de licencia para cálculo local. Para mostrar portal: roles y acceso a Cost Management de Microsoft 365. Cowork requiere elegibilidad y modelo de consumo vigentes; no activar billing, comprar capacidad, modificar Azure ni ejecutar tareas facturables.

Abre el [índice único](../../index.html) desde la raíz del curso. Usa Windows PowerShell 5.1 x64 para pruebas autenticadas. Para comandos con variables, completa los campos del panel o declara las variables en una consola limpia; nunca publiques evidencia real. Las simulaciones funcionan sin conexión.

## 1. Distinguir habilitación y acceso (READ)

Muestra la sección Copilot Cost Management. Identifica si existen capacidad/créditos, spending policies y grupo piloto; no inicies onboarding, no cambies default ni crees la asociación de cobro.

**Ruta gráfica:** Microsoft 365 admin center → Copilot → Cost Management → Spending policies y consumo.

**Resultado esperado:** Estado observado o no disponible; ningún coste generado.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://learn.microsoft.com/copilot/cowork/cowork-admin-governance)

## 2. Diseñar política de piloto (SIM)

Sobre papel, plantea grupo exclusivo y política con presupuesto ficticio de 100 créditos, alerta al 80%, revisión semanal y patrocinador. No asignar grupo ni política salvo práctica previamente autorizada con capacidad ya financiada; en esta guía no se modifica el portal.

**Ruta gráfica:** Cost Management → Spending policies → inspeccionar los campos/alcance; no guardar.

**Resultado esperado:** Diseño de control identificando responsable, acceso y presupuesto.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-credits)

## 3. Calcular consumo de muestra (SIM)

Ejecuta cálculo con presupuesto 100 y alerta 80. Repite con 50 créditos para comparar. Se trata de datos inventados, no tarifa ni consumo de Microsoft.

```powershell
& ".\lab-06\demo-03-cowork\scripts\Measure-CoworkCredits.ps1" -BudgetCredits 100 -AlertPercent 80
& ".\lab-06\demo-03-cowork\scripts\Measure-CoworkCredits.ps1" -BudgetCredits 50 -AlertPercent 80
```

**Ruta gráfica:** Abrir ../data/cowork-credits.csv o usar hoja manual.

**Resultado esperado:** 45 créditos; 45% del presupuesto de 100 y 90% del de 50; alerta solo segundo.

[Portal](https://admin.microsoft.com/) · [Documentación oficial](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)

## 4. Revisar experiencia sin ejecutar (READ)

Si ya existe entorno autorizado, muestra navegación a Cowork y áreas de consumo, sin lanzar tareas ni activar acceso. Explica cómo se consultaría /cost si está disponible en una sesión aprobada; no abras tarea facturable. Si no está habilitado, presenta propuesta y decisión de despliegue.

**Ruta gráfica:** Microsoft 365 Copilot → Cowork (si disponible); Cost Management → Usage details.

**Resultado esperado:** Recomendación de piloto y límites; ningún gasto real.

[Portal](https://m365.cloud.microsoft/chat) · [Documentación oficial](https://learn.microsoft.com/copilot/cowork/cowork-admin-governance)

## Evaluación

**Pregunta:** ¿Un límite bajo de créditos deshabilita el acceso a Cowork?

**Respuesta:** No necesariamente. El acceso se controla por una spending policy asignada a identidades; límite y alertas son controles de consumo, no sustituyen autorización.

[Lab oficial Microsoft](https://microsoftlearning.github.io/AB-650T00_administer_microsoft_365_and_ai_services/Instructions/Labs/LP3/06-roll-out-copilot-cowork.html)
