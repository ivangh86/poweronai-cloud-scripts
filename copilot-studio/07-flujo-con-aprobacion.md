# Una aprobación en Teams

Parte del flujo de [06-flujo-registrar-vacaciones.md](06-flujo-registrar-vacaciones.md), con una entrada más: `Correo`, «Valor personalizado», `User.Email`.

**Orden de los pasos cuando llega al plazo**

1. «Crear elemento», en la lista.
2. «Responder al agente», con `Resultado`:

```text
Solicitud enviada a tu responsable. Te aviso aquí cuando conteste.
```

3. «Iniciar y esperar una aprobación», tipo «Aprobar o rechazar: primero en responder».
   - Título: «Vacaciones de» y la entrada `Solicitante`.
   - Detalles: las dos fechas.
4. Condición: «Resultado» de la aprobación es igual a este texto, en inglés y con la mayúscula. No uses los campos de «Respuestas»: son una lista y meten la condición en un bucle.

```text
Approve
```

5. «Actualizar elemento», con el `ID` que devuelve «Crear elemento»: `Estado`, Aprobada o Rechazada.
6. Teams, «Publicar mensaje en un chat o canal», como «Agente de Microsoft Copilot Studio», en «Chatear con el agente», para `Correo`:

```text
Vacaciones aprobadas: del … al …
```

```text
Vacaciones rechazadas: del … al …
```

**Por qué en este orden:** el agente espera cien segundos como mucho. Si la aprobación va antes de «Responder al agente», da error (`FlowActionTimedOut`). Después de esa respuesta, el flujo puede esperar hasta treinta días.

Si con el mensaje de aprobación sale también el saludo del agente, la solicitud se registra igual.
