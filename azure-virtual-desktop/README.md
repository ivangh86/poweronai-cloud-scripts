# Azure Virtual Desktop paso a paso: scripts

Los scripts que aparecen en la serie [Azure Virtual Desktop paso a paso](https://www.youtube.com/playlist?list=PLawRLeVVfiJM), del canal [PowerOnAI Cloud](https://www.youtube.com/@PowerOnAICloud), listos para copiar.

| N.º | Script | Qué hace | Vídeo |
|---|---|---|---|
| 1 | [Comprobar las URL del agente](01-comprobar-url-agente.ps1) | Comprueba si el host llega a las direcciones que necesita el servicio. No cambia nada | [Ver](https://youtu.be/1cZwYhoz7Jg) |
| 2 | [Configurar FSLogix](02-configurar-fslogix.ps1) | Hace que el host guarde los perfiles en una carpeta de Azure Files: activa el vale de Kerberos de Microsoft Entra, FSLogix y las exclusiones de Microsoft Defender | [Ver](https://youtu.be/U6UfHFZ74QE) |
| 3 | [Comprobar FSLogix](03-comprobar-fslogix.ps1) | Muestra la versión de Windows y de FSLogix, los servicios y los ajustes. No cambia nada | [Ver](https://youtu.be/U6UfHFZ74QE) |
| 4 | [Imagen: instalar la aplicación](04-imagen-instalar-aplicacion.ps1) | Ejemplo de aplicación propia dentro de una imagen personalizada: copia la aplicación de ventas ficticia de la serie y evita la pantalla de bienvenida de Microsoft Edge | [Ver](https://youtu.be/l8WFFCWjUWE) |
| 5 | [Imagen: configurar FSLogix](05-imagen-configurar-fslogix.ps1) | Deja FSLogix y las exclusiones de Microsoft Defender dentro de la imagen. El vale de Kerberos lo añade el script integrado «Habilitar Kerberos y Azure AD» | [Ver](https://youtu.be/l8WFFCWjUWE) |
| 6 | [Imagen: configurar Office, OneDrive y Teams](06-imagen-configurar-office.ps1) | Sobre una imagen que ya tiene Microsoft 365 Apps, para máquina compartida o personal (`$compartido`): activación, actualizaciones, un mes de caché de Outlook para usuarios nuevos, OneDrive por máquina con inicio de sesión automático y Teams preparado para Azure Virtual Desktop | [Ver](https://youtu.be/rI5D44Kq7D4) |
| 7 | [Comprobar Office, OneDrive y Teams](07-comprobar-office.ps1) | Muestra en un host las versiones y los ajustes anteriores, y qué usuarios tienen ya su licencia de Office. No cambia nada | [Ver](https://youtu.be/rI5D44Kq7D4) |
| 8 | [Imagen: Windows en español](08-imagen-idioma-espanol.ps1) | Instala el español en Windows 11 y lo pone como idioma, formatos y teclado, también en la pantalla de inicio de sesión y para los usuarios nuevos. Sesión única y multisesión. | [Ver](https://youtu.be/73QGk8xFX2E) |
| 9 | [Imagen: Office en español](09-imagen-instalar-office.ps1) | Si la imagen no trae Microsoft 365 Apps, lo instala en español e inglés, y también Teams. Si ya lo trae, le añade el español y puede actualizarlo. No instala OneDrive: lo hace `06`. | [Ver](https://youtu.be/73QGk8xFX2E) |
| 10 | [Imagen: instalar una aplicación](10-imagen-instalar-app.ps1) | Plantilla para instalar cualquier aplicación; el ejemplo es Notepad++. Comprueba la huella del instalador, instala sin ventanas y se para si algo falla. | [Ver](https://youtu.be/aPO4BmOSIa8) |
| 11 | [Imagen: políticas y registro](11-imagen-politicas.ps1) | Plantilla para llevar a la imagen políticas y ajustes del registro, de la máquina y de los usuarios nuevos. | [Ver](https://youtu.be/aPO4BmOSIa8) |
| 12 | [Probar los scripts antes de compilar](12-probar-scripts-imagen.ps1) | Ejecuta los scripts de la imagen, en orden, en una máquina de prueba, y dice cuál falla y por qué. | [Ver](https://youtu.be/aPO4BmOSIa8) |
| 13 | [Validar la imagen](13-validar-imagen.ps1) | Comprueba que está todo lo que tiene que estar y, si no, termina con error. No cambia nada. | [Ver](https://youtu.be/aPO4BmOSIa8) |
| 14 | [Comprobar un host creado con la imagen](14-comprobar-host-imagen.ps1) | Muestra en un host nuevo si han llegado la aplicación, Kerberos, FSLogix, el acceso a la cuenta por el puerto 445 y las exclusiones de Microsoft Defender. No cambia nada. Cambia antes `TU-CUENTA` y la ruta de la aplicación | [Ver](https://youtu.be/S-RHTypkm1A) |
| 15 | [Consulta: qué recursos quedan](15-consulta-recursos-que-quedan.kql) | Lista las máquinas, los discos y las interfaces de red de un grupo de recursos, para ver si ha quedado algo después de retirar un host. No cambia nada | [Ver](https://youtu.be/kwX2mNNLhEE) |
| 16 | [Consulta: versión de la imagen](16-consulta-version-imagen.kql) | Muestra de qué imagen y versión salió cada máquina, antes de borrar versiones antiguas. No cambia nada | [Ver](https://youtu.be/kwX2mNNLhEE) |

Están en el orden de la serie, y se añadirán más. Donde hay que poner un dato tuyo, el script lo dice al principio.

## Cómo se usan

1. Abre el script y pulsa **Copy raw file**, el icono de copiar.
2. En el portal de Azure, entra en la máquina virtual y abre **Operaciones → Ejecutar comando → RunPowerShellScript**.
3. Pega el script. En `02-configurar-fslogix.ps1`, cambia `TU-CUENTA` por el nombre de tu cuenta de almacenamiento y, si tu carpeta no se llama `perfiles`, también ese nombre.
4. Pulsa **Ejecutar**. Después de configurar FSLogix, reinicia la máquina.

`15` y `16` no son scripts, sino consultas: en el portal, abre **Azure Resource Graph Explorer**, pega la consulta, cambia `TU-GRUPO-DE-RECURSOS` y ejecútala. Solo muestra los recursos que tu cuenta puede ver. Si acabas de borrar algo y aún sale, espera un poco y repítela.

## Antes de configurar FSLogix

- Los hosts están unidos a Microsoft Entra y tienen FSLogix instalado en su ruta habitual.
- La cuenta de almacenamiento tiene activado Kerberos en Microsoft Entra, y los usuarios tienen permiso sobre la carpeta.
- Si los usuarios son solo de nube, Windows tiene que cumplir una versión mínima: consulta la [página de Microsoft](https://learn.microsoft.com/es-es/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable).
- **`DeleteLocalProfileWhenVHDShouldApply` borra el perfil local del usuario en ese host cuando entra.** Si hay algo que conservar, cópialo antes. Si quitas esa línea no se borra nada, pero FSLogix sigue usando el perfil local en ese host, y ese perfil no viaja.
- El script se para sin cambiar nada si FSLogix no está instalado o si el host no llega a tu cuenta por el puerto 445. No detecta una errata en el nombre de la carpeta ni permisos que falten.
- Pruébalo primero en un host sin usuarios. Las comprobaciones previas y la lista de exclusiones se han actualizado con la documentación de Microsoft, y esa versión todavía no se ha probado en un host.

## Los scripts de la imagen

`04`, `05`, `06`, `08`, `09`, `10` y `11` no se ejecutan en un host: se añaden como scripts propios en la plantilla de imagen personalizada de Azure Virtual Desktop. Súbelos a un contenedor privado de tu cuenta de almacenamiento y da a la identidad de la plantilla el rol **Lector de datos de Storage Blob** sobre ese contenedor. En `05`, cambia antes `TU-CUENTA`.

`06` necesita que la imagen tenga ya Microsoft 365 Apps y Teams: porque la de partida los incluye, como las de Marketplace con Microsoft 365, o porque antes se ha ejecutado `09`. Si quieres llevar Escritorio, Documentos e Imágenes a OneDrive, escribe el identificador de tu inquilino en `$inquilino`; si lo dejas vacío, no se cambia nada de eso. El mes de caché de Outlook solo llega a usuarios nuevos: para quien ya tiene perfil, usa una directiva o Intune.

### Windows y Office en español, también en sesión única

> `08`, `09` y `06` están probados en una imagen de Windows 11 Enterprise de sesión única, sin Office de partida y con `$compartido` a `0`. No se han probado añadir el español a una imagen que ya trae Office ni esta versión de los scripts en una máquina compartida: pruébalo antes de usarlo.

El orden en la plantilla es: `08`, un reinicio, `09` y `06`.

- El idioma de Windows llega a los usuarios nuevos. Quien ya tiene perfil conserva sus formatos, su teclado y el idioma que haya elegido; puede que tenga que elegir el español en Configuración.
- Microsoft recomienda volver a instalar la última actualización acumulativa después de añadir un idioma. Los scripts no lo hacen.
- Los scripts no cambian la zona horaria.
- `$compartido` está al principio de `09` y de `06`, y tiene que llevar el mismo valor en los dos: `1` si la máquina la usan varias personas, `0` si es de una sola. De fábrica vale `1`.

Un cambio hecho a mano en un host se pierde cuando el host se sustituye. Para que dure, llévalo a la imagen o aplícalo con Intune.

## Cambiar la imagen sin compilar a ciegas

> `10`, `11`, `12` y `13` están probados en una máquina de laboratorio con Windows 11. Con tu aplicación y tus políticas, pruébalos antes de compilar.

Una compilación tarda, y si un script falla se pierde entera. Por eso los scripts se prueban antes en una máquina de usar y tirar:

1. **Cambia el script.** En `10`, los datos del principio; en `11`, las listas. Añade a `13` lo que tenga que quedar en la imagen.
2. **Crea una máquina de prueba** con la misma imagen de partida que la plantilla: el mismo Windows y la misma edición. No uses un host con usuarios.
3. **Ejecuta `12`** con «Ejecutar comando», con las direcciones de tus scripts en el orden de la plantilla. Si alguno falla, corrígelo y empieza con una máquina limpia: lo que dejó el intento anterior puede ocultar un error. Si sale `AVISO  Falta reiniciar`, marca «Agregar reinicio» en ese paso de la plantilla.
4. **Reinicia y ejecuta `13`.**
5. **Crea una plantilla nueva** importando la anterior, y pon `13` como último script.
6. **Compila**, y prueba la versión en un solo host antes de actualizar el resto.

Tres cosas que conviene saber:

- **Una plantilla ya creada no se puede modificar, y guarda su copia de los scripts.** Si cambias un script en el contenedor, la plantilla anterior sigue usando el antiguo: hay que crear otra.
- «Ejecutar comando» trabaja como sistema, no admite preguntas en pantalla, enseña solo el final de la salida y se corta a los 90 minutos.
- La máquina de prueba no cubre todo: ni las actualizaciones de Windows, ni los scripts integrados, ni el paso final que prepara la imagen para copiarla. Para eso está el host de prueba.

Los ajustes de `11` se escriben en el registro, así que no aparecen en el Editor de directivas de grupo local. Si una directiva de dominio o de Intune cambia lo mismo, manda la directiva. Para contraseñas, derechos de usuario o auditoría hace falta otra herramienta, como LGPO, de Microsoft.

## Fuentes oficiales

- [Azure Resource Graph](https://learn.microsoft.com/en-us/azure/governance/resource-graph/overview)
- [Direcciones que necesita Azure Virtual Desktop y herramienta de comprobación](https://learn.microsoft.com/en-us/azure/virtual-desktop/required-fqdn-endpoint)
- [Contenedores de perfiles de FSLogix](https://learn.microsoft.com/en-us/fslogix/configure-profile-container-tutorial)
- [Plantillas de imagen personalizadas](https://learn.microsoft.com/en-us/azure/virtual-desktop/create-custom-image-templates)
- [Idiomas en Windows 11 para Azure Virtual Desktop](https://learn.microsoft.com/en-us/azure/virtual-desktop/windows-11-language-packs)
- [Office en una imagen de Azure Virtual Desktop](https://learn.microsoft.com/en-us/azure/virtual-desktop/install-office-on-wvd-master-image)
- [Idiomas de Microsoft 365 Apps](https://learn.microsoft.com/en-us/microsoft-365-apps/deploy/overview-deploying-languages-microsoft-365-apps)
- [Consejos para crear imágenes de Windows con VM Image Builder](https://learn.microsoft.com/en-us/azure/virtual-machines/windows/image-builder-virtual-desktop#tips-for-building-windows-images)
- [Solucionar problemas de VM Image Builder](https://learn.microsoft.com/en-us/azure/virtual-machines/linux/image-builder-troubleshoot)
- [Ejecutar comando en una máquina virtual](https://learn.microsoft.com/en-us/azure/virtual-machines/windows/run-command)
- [LGPO y el kit de cumplimiento de seguridad](https://learn.microsoft.com/en-us/windows/security/operating-system-security/device-management/windows-security-configuration-framework/security-compliance-toolkit-10)
- [Activación compartida de Microsoft 365 Apps](https://learn.microsoft.com/en-us/microsoft-365-apps/licensing-activation/overview-shared-computer-activation)
- [Teams en Azure Virtual Desktop](https://learn.microsoft.com/en-us/azure/virtual-desktop/teams-on-avd)
- [Ajustes de FSLogix](https://learn.microsoft.com/en-us/fslogix/reference-configuration-settings)
- [Requisitos y exclusiones del antivirus](https://learn.microsoft.com/en-us/fslogix/overview-prerequisites)

Norte Logística, la empresa de los vídeos, es ficticia. [Volver a todas las series](../README.md).
