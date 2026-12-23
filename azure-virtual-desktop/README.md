# Azure Virtual Desktop paso a paso: scripts

Los scripts que aparecen en la serie [Azure Virtual Desktop paso a paso](https://www.youtube.com/playlist?list=PLawRLeVVfiJM), del canal [PowerOnAI Cloud](https://www.youtube.com/@PowerOnAICloud), listos para copiar.

| N.º | Script | Qué hace | Vídeo |
|---|---|---|---|
| 1 | [Comprobar las URL del agente](01-comprobar-url-agente.ps1) | Comprueba si el host llega a las direcciones que necesita el servicio. No cambia nada | [Ver](https://youtu.be/1cZwYhoz7Jg) |
| 2 | [Configurar FSLogix](02-configurar-fslogix.ps1) | Hace que el host guarde los perfiles en una carpeta de Azure Files: activa el vale de Kerberos de Microsoft Entra, FSLogix y las exclusiones de Microsoft Defender | |
| 3 | [Comprobar FSLogix](03-comprobar-fslogix.ps1) | Muestra la versión de Windows y de FSLogix, los servicios y los ajustes. No cambia nada | |
| 4 | [Imagen: instalar la aplicación](04-imagen-instalar-aplicacion.ps1) | Ejemplo de aplicación propia dentro de una imagen personalizada: copia la aplicación de ventas ficticia de la serie y evita la pantalla de bienvenida de Microsoft Edge | |
| 5 | [Imagen: configurar FSLogix](05-imagen-configurar-fslogix.ps1) | Deja FSLogix y las exclusiones de Microsoft Defender dentro de la imagen. El vale de Kerberos lo añade el script integrado «Habilitar Kerberos y Azure AD» | |
| 6 | [Imagen: configurar Office, OneDrive y Teams](06-imagen-configurar-office.ps1) | Sobre una imagen que ya trae Microsoft 365 Apps: activación compartida, sin actualizaciones automáticas, un mes de caché de Outlook para usuarios nuevos, OneDrive por máquina con inicio de sesión automático y Teams preparado para Azure Virtual Desktop | |
| 7 | [Comprobar Office, OneDrive y Teams](07-comprobar-office.ps1) | Muestra en un host las versiones y los ajustes anteriores, y qué usuarios tienen ya su licencia de Office. No cambia nada | |

Están en el orden de la serie, y se añadirán más. Donde hay que poner un dato tuyo, el script lo dice al principio.

## Cómo se usan

1. Abre el script y pulsa **Copy raw file**, el icono de copiar.
2. En el portal de Azure, entra en la máquina virtual y abre **Operaciones → Ejecutar comando → RunPowerShellScript**.
3. Pega el script. En `02-configurar-fslogix.ps1`, cambia `TU-CUENTA` por el nombre de tu cuenta de almacenamiento y, si tu carpeta no se llama `perfiles`, también ese nombre.
4. Pulsa **Ejecutar**. Después de configurar FSLogix, reinicia la máquina.

## Antes de configurar FSLogix

- Los hosts están unidos a Microsoft Entra y tienen FSLogix instalado en su ruta habitual.
- La cuenta de almacenamiento tiene activado Kerberos en Microsoft Entra, y los usuarios tienen permiso sobre la carpeta.
- Si los usuarios son solo de nube, Windows tiene que cumplir una versión mínima: consulta la [página de Microsoft](https://learn.microsoft.com/es-es/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable).
- **`DeleteLocalProfileWhenVHDShouldApply` borra el perfil local del usuario en ese host cuando entra.** Si hay algo que conservar, cópialo antes o quita esa línea.
- Pruébalo primero en un host sin usuarios.

## Los scripts de la imagen

`04`, `05` y `06` no se ejecutan en un host: se añaden como scripts propios en la plantilla de imagen personalizada de Azure Virtual Desktop. Súbelos a un contenedor privado de tu cuenta de almacenamiento y da a la identidad de la plantilla el rol **Lector de datos de Storage Blob** sobre ese contenedor. En `05`, cambia antes `TU-CUENTA`.

`06` necesita una imagen de partida que ya incluya Microsoft 365 Apps y Teams, como las de Marketplace con Microsoft 365. Si quieres llevar Escritorio, Documentos e Imágenes a OneDrive, escribe el identificador de tu inquilino en `$inquilino`; si lo dejas vacío, no se cambia nada de eso. El mes de caché de Outlook solo llega a usuarios nuevos: para quien ya tiene perfil, usa una directiva o Intune.

Un cambio hecho a mano en un host se pierde cuando el host se sustituye. Para que dure, llévalo a la imagen o aplícalo con Intune.

## Fuentes oficiales

- [Direcciones que necesita Azure Virtual Desktop y herramienta de comprobación](https://learn.microsoft.com/en-us/azure/virtual-desktop/required-fqdn-endpoint)
- [Contenedores de perfiles de FSLogix](https://learn.microsoft.com/en-us/fslogix/configure-profile-container-tutorial)
- [Plantillas de imagen personalizadas](https://learn.microsoft.com/en-us/azure/virtual-desktop/create-custom-image-templates)
- [Activación compartida de Microsoft 365 Apps](https://learn.microsoft.com/en-us/microsoft-365-apps/licensing-activation/overview-shared-computer-activation)
- [Teams en Azure Virtual Desktop](https://learn.microsoft.com/en-us/azure/virtual-desktop/teams-on-avd)
- [Ajustes de FSLogix](https://learn.microsoft.com/en-us/fslogix/reference-configuration-settings)
- [Requisitos y exclusiones del antivirus](https://learn.microsoft.com/en-us/fslogix/overview-prerequisites)

Norte Logística, la empresa de los vídeos, es ficticia. [Volver a todas las series](../README.md).
