#!/usr/bin/env bash
# Pide la página de un servidor desde otra máquina de la red.
# Se ejecuta en la máquina que NO consigue llegar: en el portal, «Ejecutar comando» > RunShellScript.
# Cambia los dos valores por los de tu servidor.
SERVIDOR="TU-DIRECCION-PRIVADA"
PUERTO="8080"

if [ "$SERVIDOR" = "TU-DIRECCION-PRIVADA" ]; then echo "Cambia SERVIDOR antes de ejecutarlo."; exit 1; fi

# Si en cinco segundos no hay respuesta, se rinde:
# «timed out»: el paquete no llega o no vuelve; mira las reglas de red.
# «refused»: llega, pero no hay nada escuchando en ese puerto; mira la aplicación.
curl -sS --max-time 5 "http://$SERVIDOR:$PUERTO"
