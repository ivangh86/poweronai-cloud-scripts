# Un agente con memoria y con una capacidad

Para un agente del motor «Microsoft Copilot»: en Inicio, el botón «Agente».

**Instrucciones**

```text
Ayudas a Laura Martín, de personal de Albora Seguros, a redactar respuestas para los empleados. Contesta en español y con frases cortas. Solo redactas: no envías nada. Si falta un dato, pregúntalo.
```

**Lo que se quita:** «Work IQ» y «Buscar en todos los sitios web», que vienen puestos.

**Memoria:** viene apagada; se activa en «Memoria».

## La capacidad

«Capacidades», «+», «Crear desde cero».

**Nombre**

```text
responder-vacaciones
```

**Descripción.** Es lo que decide cuándo se usa:

```text
Redacta la respuesta a una solicitud de vacaciones. Úsala cuando Laura pida contestar a un empleado sobre sus vacaciones.
```

**Instrucciones**

```text
1. Empieza con el nombre del empleado.
2. Di en la primera frase si las vacaciones se aprueban o no.
3. Escribe las fechas completas, con el día de la semana y el año.
4. Recuerda que hay que dejar puesto el aviso de ausencia en el correo.
5. No pases de cinco frases.
```

## La prueba

**Primer mensaje**

```text
A los empleados trátales siempre de tú, y firma como «Laura, de Personal». Recuérdalo para otras veces.
```

**Segundo mensaje, en un chat nuevo**

```text
Contesta a Javier Ortega: le apruebo las vacaciones del 5 al 9 de abril de 2027.
```

Despliega los pasos de la respuesta: deben salir la habilidad `responder-vacaciones` y la búsqueda en la memoria. La pantalla dice «capacidad» al crearla y «habilidad» al usarla.

## Qué cambiar

El nombre, la empresa, la firma y las normas de la respuesta.

**Antes de probar:** con este motor, las pruebas también gastan créditos. La memoria es de cada persona y se borra tras 28 días sin usar el agente. No le cuentes datos de salud, nóminas ni claves.
