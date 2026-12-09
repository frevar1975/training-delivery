# AB-650 · Lab 1 · Delivery E5

Entrenamiento Certero, Perú · Guía del instructor para una práctica de 40 minutos. Los resultados de esta guía son esperados para el escenario, no registros del tenant.

## Preparación

Usá el tenant de laboratorio y sus credenciales desde Lab Info. Los nueve usuarios preparados para el curso conservan sus licencias. Si el tenant preconfigurado muestra 20/20 ocupadas en Microsoft 365 E5 (no Teams) y Teams Enterprise, liberá ambos productos de Christie Cline y Debra Berger, según el guion del lab. En un tenant propio, usá puestos E5 libres o cuentas de prueba autorizadas. Prepará los reportes de SEA-DEV1 y SEA-DEV2 antes de clase: el guion estima 5–10 minutos por prueba. Usá resultados rotulados como simulados si falta un cliente.

## 1. Configuración base · 10 min

1. **4 min · Perfil.** Microsoft 365 admin center → Show all → Settings → Org settings → Organization profile → Organization information. Guardá el correo del administrador del lab como Technical contact. Reabrí el panel para comprobarlo. Mostrá Edit address → Billing accounts → Contoso → Sold to address. Si tu entorno es propio, conservá la dirección real. Si Contoso devuelve un error de guardado, registrá «dirección sin cambios» y continuá.
2. **3 min · Tema e informes.** Custom themes → Default theme → Colors → Navigation bar color: `#0F6CBD`. Verificá el contraste 4.5:1 y guardá. En Org settings → Services → Reports, comprobá Conceal user, group, and site names in all reports.
3. **3 min · DNS.** Caso ficticio de Contoso. `MS=ms12345678` verifica propiedad, el MX dirige correo entrante y el SPF `v=spf1 -all` excluye a todos los emisores. Si Exchange Online es el único emisor, la respuesta es `v=spf1 include:spf.protection.outlook.com -all`. Analizalo sin tocar DNS.

## 2. Licencias por grupo · 15 min

1. **4 min:** en Billing → Licenses verificá dos puestos libres de E5. En Users → Active users → Add a user creá a **Hana Kimura** (`HanaK`) y **Marco Rossi** (`MarcoR`) con el dominio del lab y la opción Create user without product license. Comprobá que ambos figuren Unlicensed.
2. **4 min:** en Entra → Groups → All groups creá dos grupos Security con membresía Assigned. Agregá a Hana a `LAB1-Licensing-Direct` y a Marco a `LAB1-Licensing-Nested`. Desde Members en el grupo Direct agregá el grupo Nested. Pedí que predigan quién recibirá E5.
3. **4 min:** Microsoft 365 admin center → Billing → Licenses → Microsoft 365 E5 (no Teams) → Assign licenses. Asigná solo al grupo Direct. Comprobá Assignment type = Group y, tras el procesamiento, el estado de ambos usuarios. Si tarda, revisá Errors & issues y retomá la verificación.
4. **3 min:** asigná el mismo SKU al grupo Nested. Confirmá que Marco recibe E5. En Marco → Licenses and apps → Apps, buscá Microsoft Entra ID P2 y anotá el nombre exacto del plan de Defender for Office 365 que aparece. Cerrá sin guardar. Los puestos de Teams Enterprise liberados quedan disponibles. En este entorno E5 se trabaja con Copilot Chat. Los derechos completos de Microsoft 365 Copilot y Agent 365 quedan fuera de esta validación.

| Estado | Hana | Marco | E5 asignadas en el tenant del curso |
|---|---|---|---|
| Después de liberar los puestos | Sin licencia | Sin licencia | 18/20 |
| E5 solo para Direct | E5 | Sin licencia | 19/20 |
| E5 para Direct y Nested | E5 | E5 | 20/20 |

## 3. Salud, conectividad y recuperación · 15 min

1. **4 min · Service Health.** Desde SEA-DEV1, abrí Health → Service health. Revisá Overview e Issue history y registrá el ID de un caso reciente. En Customize → Email, activá notificaciones para la dirección principal, los tres tipos de aviso y todos los servicios.
2. **5 min · Comparación.** Mostrá Health → Network connectivity → Network connectivity test y traé los detalles de ambas pruebas. Compará salida a Internet, front door de Exchange, HTTPS/WSS de Copilot y pérdida UDP de Teams. Si ambos clientes comparten salida y presentan pérdida similar sin incidente coincidente, investigá la ruta compartida como hipótesis. Una segunda red ayuda a comprobarla.
3. **2 min · Microsoft 365 Backup.** Settings → Microsoft 365 Backup → Go to Pay-as-you-go. Identificá el bloqueo de Add a billing policy y los roles Owner o Contributor sobre una suscripción Azure. En Services, ubicá Connect a policy. Terminá la inspección en ese punto.
4. **4 min · Recuperación.** Excel de Finanzas sobrescrito, con otros archivos editados después. Primero revisá historial de versiones. Para el caso con Backup y punto válido, elegí Selected content only y una carpeta nueva. El propietario del sitio y el responsable de Finanzas aprueban el punto previo a la sobrescritura. El propietario valida el contenido recuperado. La decisión se discute en clase sin ejecutar la restauración.

Conservá usuarios, grupos y configuración para el Lab 2.

## Referencias

- [Licencias por grupos](https://learn.microsoft.com/microsoft-365/admin/manage/manage-group-licenses)
- [Prueba de conectividad de Microsoft 365](https://learn.microsoft.com/microsoft-365/enterprise/office-365-network-mac-perf-onboarding-tool)
- [Configurar Microsoft 365 Backup](https://learn.microsoft.com/microsoft-365/backup/backup-setup)
- [Restaurar datos con Microsoft 365 Backup](https://learn.microsoft.com/microsoft-365/backup/backup-restore-data)
