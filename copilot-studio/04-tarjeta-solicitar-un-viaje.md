# Un formulario en el chat

**Tema:** Solicitar un viaje, con el desencadenador «El agente elige».

**Descripción**

```text
Recoge los datos para pedir un viaje de trabajo: destino, fecha de salida, fecha de vuelta y motivo. Úsalo cuando la persona quiera pedir o solicitar un viaje. No lo uses para dudas sobre límites, dietas o gastos.
```

**Código de la tarjeta** (nodo «Preguntar con tarjeta adaptable»; en Teams, versión 1.5 o anterior)

```json
{
  "$schema": "http://adaptivecards.io/schemas/adaptive-card.json",
  "type": "AdaptiveCard",
  "version": "1.5",
  "body": [
    { "type": "TextBlock", "text": "Solicitar un viaje", "weight": "Bolder", "size": "Medium", "wrap": true },
    { "type": "Input.Text", "id": "destino", "label": "Destino", "isRequired": true, "errorMessage": "Escribe el destino." },
    { "type": "Input.Date", "id": "salida", "label": "Salida", "isRequired": true, "errorMessage": "Elige el día de salida." },
    { "type": "Input.Date", "id": "vuelta", "label": "Vuelta", "isRequired": true, "errorMessage": "Elige el día de vuelta." },
    {
      "type": "Input.ChoiceSet", "id": "motivo", "label": "Motivo", "isRequired": true, "errorMessage": "Elige un motivo.",
      "choices": [
        { "title": "Visita a cliente", "value": "Visita a cliente" },
        { "title": "Reunión interna", "value": "Reunión interna" },
        { "title": "Formación", "value": "Formación" }
      ]
    }
  ],
  "actions": [
    { "type": "Action.Submit", "title": "Enviar" }
  ]
}
```

La tarjeta crea sola las variables `destino`, `salida`, `vuelta` y `motivo`.

**Mensaje final**

```text
Viaje a {Topic.destino}, del {Text(Topic.salida, "d/m")} al {Text(Topic.vuelta, "d/m")}. Motivo: {Topic.motivo}. Estos son tus datos: todavía no se ha enviado la solicitud.
```

Las variables se insertan con «{x}» y las fórmulas de las fechas con «fx». Sin la fórmula, la fecha sale en formato americano.

Fórmula de cada fecha:

```text
Text(Topic.salida, "d/m")
```

```text
Text(Topic.vuelta, "d/m")
```

**Último nodo:** «Administración de temas», «Finalizar todos los temas».

La tarjeta no comprueba que la vuelta sea posterior a la salida.
