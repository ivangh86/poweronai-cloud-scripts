#!/bin/bash
# Un enlace a un solo archivo de Azure Storage, de solo lectura, firmado con tu usuario. En Cloud Shell (Bash):
#   bash enlace.sh crear  TU-CUENTA TU-CONTENEDOR carpeta/archivo.jpg [minutos, 15 si no dices nada]
#   bash enlace.sh anular TU-CUENTA TU-GRUPO        (corta TODOS los enlaces de la cuenta firmados con usuarios)
# Necesitas un rol de datos en la cuenta, como «Lector de datos de Storage Blob», aunque seas propietario.
set -euo pipefail
case "${1:-}" in
  crear)
    [ $# -ge 4 ] || { sed -n '2,5p' "$0"; exit 1; }
    az storage blob generate-sas --account-name "$2" -c "$3" -n "$4" --permissions r --https-only \
      --expiry "$(date -u -d "+${5:-15} minutes" +%Y-%m-%dT%H:%MZ)" --auth-mode login --as-user --full-uri -o tsv ;;
  anular)
    [ $# -eq 3 ] || { sed -n '2,5p' "$0"; exit 1; }
    az storage account revoke-delegation-keys -n "$2" -g "$3"
    echo "Hecho. Puede tardar: comprueba que el enlace ya no abre." ;;
  *) sed -n '2,5p' "$0"; exit 1 ;;
esac
