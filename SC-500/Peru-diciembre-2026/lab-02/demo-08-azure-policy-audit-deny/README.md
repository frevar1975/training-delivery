# SC-500 · Demo 08 — Azure Policy: Audit frente a Deny

Clase 2 · 16 dic 2026 · duración estimada 40 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. TENANT AZURE es un tercer directorio independiente; no uses TENANT ANTIGUO (AB-650) ni TENANT COPILOT MCT.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Finanzas exige CentroCosto; los equipos olvidan etiquetar recursos.
- **Solución:** Auditar primero, luego denegar recursos sin etiqueta en grupo aislado.
- **Analogía:** Audit es una advertencia; Deny es el torniquete que no permite pasar.
- **Arquitectura:** Solicitud ARM → Policy CentroCosto → Audit: permitido / no conforme → Deny: rechazado

![Arquitectura de práctica — Azure Policy: Audit frente a Deny](../../arquitecturas/demo-08.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-08.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permiso Resource Policy Contributor o equivalente en alcance de práctica; política custom a nivel de suscripción y asignación SOLO al grupo.

**Costo y alcance:** NSG sin asociaciones, sin costo directo; no aplicar Deny fuera del RG. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-02\demo-08-azure-policy-audit-deny\index.html
# Alternativa recomendada: servidor local para compartir configuración
.\Start-SC500.cmd
```

Abre una consola PowerShell 7 dedicada a Azure. Completa el inicio de sesión y comprueba el contexto antes de pegar los bloques:
```powershell
$sc500Azure = & .\Get-SC500LocalProfile.ps1 -Profile azure
& .\Connect-SC500AzureProfile.ps1
$tenantAzure = $sc500Azure.tenantId
$subscriptionAzure = $sc500Azure.subscriptionId
$testUserAzure = $sc500Azure.testUser
& .\Test-DemoRequisitos.ps1
```

## 1. Inspeccionar el entorno

**Qué y por qué:** Comprueba el contexto; no crea nada.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action Inspect
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Crear definición y asignación Audit

**Qué y por qué:** La definición exige existencia de CentroCosto en recursos compatibles; no valida el valor.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action Prepare -Apply
```

**Ruta gráfica:** Azure → Policy → Definitions → crear política personalizada modo Indexed, condición tag CentroCosto exists false; efecto parametrizado Audit/Deny; Assign scope solo RG.

**Resultado esperado:** Asignación sc500-audit únicamente en el grupo de demo; espera evaluación.

## 3. Intentar recurso sin etiqueta bajo Audit

**Qué y por qué:** Audit no bloquea la solicitud; la evaluación no es instantánea.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action TestAudit -Apply
```

**Ruta gráfica:** RG → Create network security group sin CentroCosto; Policy → Compliance.

**Resultado esperado:** NSG aislado creado, posteriormente no conforme por CentroCosto. Si falla por otra política, revisar el identificador.

## 4. Asignar efecto Deny al mismo alcance

**Qué y por qué:** Deny no corrige automáticamente los recursos anteriores; bloquea nuevas solicitudes no conformes.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action EnableDeny -Apply
```

**Ruta gráfica:** Azure Policy → Assignments → nueva asignación con efecto Deny, scope del laboratorio.

**Resultado esperado:** Asignación Deny visible; esperar propagación antes de TestDeny.

## 5. Comparar creación rechazada y permitida

**Qué y por qué:** El único cambio entre intentos es la etiqueta CentroCosto.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action TestDeny -Apply
```

**Ruta gráfica:** Crear NSG sin etiqueta, leer error; repetir con CentroCosto=Finanzas.

**Resultado esperado:** RequestDisallowedByPolicy para un recurso único; creación etiquetada exitosa.

## 6. Roles personalizados y Access Reviews

**Qué y por qué:** Complemento 1C: separar lectura de permisos privilegiados y revisar justificación. Requiere rol/permiso y licensing.

**Ruta gráfica:** IAM → Roles → Add custom role → acciones Microsoft.Resources/subscriptions/resourceGroups/read y alcance controlado; Entra → Identity Governance → Access reviews, usar grupo test y revisar resultado antes de aplicar. Retirar solo objetos de práctica.

**Resultado esperado:** Rol custom limitado a lectura de RG; revisión de asignación sobredimensionada, sin autoaplicar resultados.

## 7. Retirar asignaciones, definición y grupo

**Qué y por qué:** La definición custom vive en suscripción; quitar solo si es la definición exacta y no se utiliza fuera de la demo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 08 -Action Cleanup -Apply
```

**Ruta gráfica:** Policy → Assignments → sc500-audit/sc500-deny en RG; Definitions → SC500 PE CentroCosto sufijo exacto; eliminar grupo.

**Resultado esperado:** Asignaciones de demo retiradas, definición propia eliminada y grupo en eliminación.

## Errores y corrección

- **RequestDisallowedByPolicy**: Leer policyAssignment y evaluationDetails; si el requisito es CentroCosto, añadir etiqueta.
- **Deny todavía permite**: Propagación; esperar y usar nombre nuevo; no modificar políticas de producción.
- **Audit sin Compliance**: Evaluación asíncrona; revisar asignación y Trigger scan en portal.

## Fuente oficial
- [Gobierno y RBAC (1C) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-08-azure-policy-audit-deny/index.html)
