# Un agente que se activa con un archivo nuevo

Usa un agente aparte, con una sola herramienta y sin compartir.

**Descripción**

```text
Apunta en la lista las solicitudes de vacaciones que llegan como documento.
```

**Instrucciones**

```text
Recibes avisos de archivos nuevos en la carpeta de solicitudes. Usa solo los datos del aviso. No pidas datos ni que nadie inicie sesión.
```

**Herramienta:** la de [05-herramienta-apuntar-vacaciones.md](05-herramienta-apuntar-vacaciones.md), con las credenciales del creador y sin confirmación. `Solicitante`, `Empieza` y `Termina`, con «Relleno dinámico con IA».

**Desencadenador:** SharePoint, «Cuando se crea un archivo (solo propiedades)».

**Encargo.** `[Cuerpo]` es el campo dinámico que ya viene puesto. Cambia el año por el que toque.

```text
Ha llegado un archivo nuevo. Usa su nombre. Si es una solicitud de vacaciones, apúntala en la lista con el nombre de la persona y las fechas de inicio y de fin, del año [AÑO]. Si falta algún dato, no apuntes nada. Datos del archivo: [Cuerpo]
```

**Nombre del archivo de ejemplo**

```text
Vacaciones - Javier Ortega - del 14 al 18 de junio.docx
```

**Antes de publicar:** cada aviso gasta créditos, y la licencia de Microsoft 365 Copilot no los cubre. El agente actúa con la cuenta de quien creó el desencadenador. Si solo estabas probando, bórralo y comprueba en la ficha del agente que ya no está.
