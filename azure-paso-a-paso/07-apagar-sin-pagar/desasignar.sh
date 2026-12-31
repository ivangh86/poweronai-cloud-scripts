#!/usr/bin/env bash
# Enseña el estado de tus máquinas virtuales y desasigna una, para dejar de pagar su procesador y su memoria.
# Se ejecuta en Cloud Shell o en un equipo con la CLI de Azure.
# Cambia los dos valores por los tuyos. Sin cambiarlos, solo enseña la lista.
GRUPO="TU-GRUPO"
MAQUINA="TU-MAQUINA"

# «VM stopped»: apagada, y se sigue cobrando. «VM deallocated»: desasignada, ya no se cobra la máquina.
az vm list --show-details --query "[].{Maquina:name, Grupo:resourceGroup, Estado:powerState}" --output table

if [ "$GRUPO" = "TU-GRUPO" ] || [ "$MAQUINA" = "TU-MAQUINA" ]; then echo "Cambia GRUPO y MAQUINA para desasignar una."; exit 1; fi

# Si está encendida, la apaga. El disco se conserva y se sigue pagando; lo que haya en un disco temporal se pierde.
# No uses «az vm stop» para esto: apaga la máquina, pero se sigue facturando.
az vm deallocate --resource-group "$GRUPO" --name "$MAQUINA"
