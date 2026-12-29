# Un flujo que comprueba el plazo y apunta la solicitud

**Desencadenador:** «Cuando un agente llama al flujo», con tres entradas de texto: `Solicitante`, `Empieza` y `Termina`. En la descripción de las dos fechas:

```text
Fecha en formato aaaa-mm-dd
```

**Condición:** `Empieza` «es mayor o igual que» esta expresión. Escríbela a mano: al pegarla, a nosotros nos la dio por no válida.

```text
addDays(utcNow(),15,'yyyy-MM-dd')
```

Compara textos, así que solo vale si la fecha llega como aaaa-mm-dd. Cuenta días naturales.

**Si llega al plazo**

1. SharePoint, «Crear elemento», en la lista «Solicitudes de vacaciones».
2. Teams, «Publicar un mensaje en un chat o canal». Para escribir la fecha como «14 de junio»:

```text
replace(formatDateTime(triggerBody()?['text_1'],'d MMMM','es-ES'),' ',' de ')
```

   `text_1` es la segunda entrada (`Empieza`); `text_2`, la tercera (`Termina`). Comprueba los nombres en tu flujo.

3. «Responder al agente», con la salida `Resultado`:

```text
Solicitud apuntada. Estado: pendiente.
```

**Si no llega,** «Responder al agente», con la misma salida:

```text
No llega al plazo: hay que pedirlas con al menos 15 días de antelación. No se ha apuntado.
```

**Descripción de la herramienta en el agente**

```text
Registra una solicitud de vacaciones de un empleado. Úsala cuando pida vacaciones y dé la fecha de inicio y la de fin.
```

- `Solicitante`: «Valor personalizado», `User.DisplayName`.
- «Finalización»: «Enviar respuesta específica», con la variable `Resultado`.
- Publica el flujo: si solo lo guardas, el agente no lo ve.
- Si ya tenías otra herramienta para apuntar solicitudes, apágala.
