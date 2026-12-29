# Apuntar una solicitud en una lista de SharePoint

**Lista «Solicitudes de vacaciones»**

| Columna | Tipo |
|---|---|
| Título | Texto (valor fijo: Vacaciones) |
| Solicitante | Una línea de texto |
| Empieza | Fecha, sin hora |
| Termina | Fecha, sin hora |
| Estado | Elección: Pendiente, Aprobada, Rechazada. Por defecto, Pendiente |

**Herramienta:** conector de SharePoint, «Crear elemento».

**Descripción**

```text
Apunta una solicitud de vacaciones cuando un empleado la pide y da las fechas de inicio y de fin.
```

**Añadido a las instrucciones del agente**

```text
Si un empleado pide vacaciones y da las fechas, apunta la solicitud con la herramienta. No le mandes al portal.
```

**Solicitante:** «Valor personalizado», con la variable `User.DisplayName`.

**Confirmación antes de ejecutar.** Escribe el mensaje: vacío se deja guardar, pero da error al ejecutarse. Fórmulas para enseñar las fechas como día/mes:

```text
Text(Topic.Input.item.Empieza, "dd/mm")
```

```text
Text(Topic.Input.item.Termina, "dd/mm")
```

**Respuesta final**

```text
Solicitud apuntada. Estado: pendiente.
```
