# SC-500 · Demo 01 — Azure RBAC y mínimo privilegio

Clase 1 · 14 dic 2026 · duración estimada 25 min. Adaptación docente; pendiente de prueba integral en tenant real.

**Perfil obligatorio: SUSCRIPCIÓN AZURE ACTUAL.** Usa el Tenant ID del directorio asociado a la suscripción autorizada (verifícalo con Azure CLI y el filtro Directorio + suscripción del portal). No uses los UPN, el Tenant ID ni los permisos del nuevo MCT como sustitutos. TENANT AZURE es un tercer directorio independiente; no uses TENANT ANTIGUO (AB-650) ni TENANT COPILOT MCT.

**Aplicación a este demo:** El usuario Reader/Contributor debe pertenecer o estar autorizado en el directorio de la suscripción Azure, no al MCT por defecto.

[Matriz de entornos y configuración](../../ENTORNOS.md).

## Problema → solución
- **Problema:** Un desarrollador necesita consultar recursos sin escribir.
- **Solución:** Limitar Reader al grupo, comprobar la denegación y comparar con Contributor.
- **Analogía:** Una tarjeta de visitante no concede llaves de mantenimiento.
- **Arquitectura:** Usuario de prueba → RBAC en grupo → Reader: lectura → Contributor: escritura

![Arquitectura de práctica — Azure RBAC y mínimo privilegio](../../arquitecturas/demo-01.svg)

[Ampliar o descargar SVG](../../arquitecturas/demo-01.svg) · [Galería de arquitecturas](../../arquitecturas.html).


## Requisitos
Permiso para asignar RBAC; usuario de prueba sin roles heredados de escritura. Dos sesiones con AZURE_CONFIG_DIR distintos.

**Costo y alcance:** Grupo y asignaciones sin recursos facturables. Solo tenant y suscripción de laboratorio. No elijas dos rutas de escritura para el mismo recurso.

## Abrir desde PowerShell 7

Desde la raíz del repositorio:
```powershell
Set-Location .\SC-500\Peru-diciembre-2026
Invoke-Item .\lab-01\demo-01-azure-rbac\index.html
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
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action Inspect
```

**Ruta gráfica:** Azure → Resource groups → grupo de la demo.

**Resultado esperado:** Grupo inexistente o marcado para la demo; inventario visible.

## 2. Preparar Reader

**Qué y por qué:** Se asigna únicamente al grupo nuevo.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action Prepare -Apply
```

**Ruta gráfica:** RG → Access control (IAM) → Add role assignment → Reader → usuario de prueba.

**Resultado esperado:** Reader directo; revisar además herencia y grupos.

## 3. Entrar como desarrollador

**Qué y por qué:** Separar la identidad evita atribuir resultados al administrador.

**Ruta gráfica:** Abre otra consola PowerShell 7. Ejecuta `.\Connect-SC500AzureProfile.ps1 -TestUser` en esa consola; utiliza el mismo perfil Azure y la cuenta de prueba separada. Los pasos TestReader y Validate esperan el usuario de prueba, no el administrador.

**Resultado esperado:** Usuario de prueba confirmado; no usar permisos de administrador.

## 4. Demostrar lectura y rechazo de escritura

**Qué y por qué:** La autenticación funciona, pero Reader no permite editar etiquetas.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action TestReader -Apply
```

**Ruta gráfica:** En sesión privada del usuario: RG → Tags → intenta cambiar solo SC500Demo. Si permite guardar, revisar roles efectivos.

**Resultado esperado:** Lectura permitida; AuthorizationFailed al escribir.

## 5. Cambiar a Contributor controlado

**Qué y por qué:** La misma identidad recibe permiso de edición, no de asignación RBAC.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action Remediate -Apply
```

**Ruta gráfica:** En consola de administrador, IAM del grupo → Add Contributor → retirar Reader directo de este usuario.

**Resultado esperado:** Contributor directo y Reader retirado solo del grupo de demo.

## 6. Repetir escritura como usuario de prueba

**Qué y por qué:** Comparar exactamente el mismo tipo de operación.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action Validate -Apply
```

**Ruta gráfica:** RG → Tags → editar SC500Demo; comparar definición Contributor frente a Owner.

**Resultado esperado:** Etiqueta ContributorTest visible.

## 7. Retirar el laboratorio

**Qué y por qué:** Elimina únicamente el grupo marcado de esta práctica. Guarda primero la evidencia.

```powershell
& .\Invoke-SC500Demo.ps1 -Demo 01 -Action Cleanup -Apply
```

**Ruta gráfica:** Azure → Resource groups → verifica la marca SC500Lab → Delete resource group. No borres grupos ajenos.

**Resultado esperado:** Eliminación iniciada; confirmar false en una consulta posterior.

## Errores y corrección

- **AuthorizationFailed persiste**: Propagación o usuario equivocado; renovar sesión y revisar IAM sin conceder Owner.
- **Escritura funciona con Reader**: Existe rol heredado/grupo; detener y elegir otro usuario.

## Fuente oficial
- [Gobierno y RBAC (1C) – índice oficial Microsoft](https://microsoftlearning.github.io/mslearn-sec-identity/)
- [Material anterior](../../demo-01-azure-rbac/README.md)
