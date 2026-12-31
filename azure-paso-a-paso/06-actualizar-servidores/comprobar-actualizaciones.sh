#!/usr/bin/env bash
# Mira qué actualizaciones le faltan a una máquina virtual con Linux y, si se lo pides, las instala.
# Se ejecuta en Cloud Shell o en un equipo con la CLI de Azure. La máquina tiene que estar encendida.
#   bash comprobar-actualizaciones.sh            solo comprueba, no instala nada
#   bash comprobar-actualizaciones.sh instalar   instala ahora; la máquina puede reiniciarse
# Cambia los dos valores por los tuyos.
GRUPO="TU-GRUPO"
MAQUINA="TU-MAQUINA"

if [ "$GRUPO" = "TU-GRUPO" ] || [ "$MAQUINA" = "TU-MAQUINA" ]; then echo "Cambia GRUPO y MAQUINA antes de ejecutarlo."; exit 1; fi

if [ "$1" = "instalar" ]; then
  # Lo mismo que «Actualización única» en el portal, con un máximo de dos horas.
  # Si el servidor es importante, haz antes una copia de seguridad.
  az vm install-patches --resource-group "$GRUPO" --name "$MAQUINA" \
    --maximum-duration PT2H --reboot-setting IfRequired \
    --classifications-to-include-linux Critical Security Other
else
  # Lo mismo que «Comprobar la disponibilidad de actualizaciones».
  az vm assess-patches --resource-group "$GRUPO" --name "$MAQUINA"
fi
