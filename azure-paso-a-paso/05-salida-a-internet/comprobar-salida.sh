#!/usr/bin/env bash
# Comprueba si una máquina Linux (Ubuntu o Debian) sale a Internet y con qué dirección.
# Se ejecuta dentro de la máquina: en el portal, «Ejecutar comando» > RunShellScript.

# 1. Descarga la lista de actualizaciones. Si no hay salida, tarda y acaba en «connection timed out».
sudo apt update

# 2. Dirección pública con la que sale. Con una puerta de enlace NAT, tiene que ser la suya.
curl -s --max-time 10 https://api.ipify.org || echo "Sin salida a Internet"
