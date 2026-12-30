#!/usr/bin/env bash
# Crea la página de tarifas y la sirve en el puerto 8080.
# Se pega en el terminal de la máquina: no necesita Internet ni instalar nada.

mkdir -p ~/tarifas
cat > ~/tarifas/index.html <<'HTML'
<!doctype html>
<meta charset="utf-8">
<title>Tarifas</title>
<h1>Tarifas de Albora Seguros</h1>
<ul>
  <li>Auto: 32 euros al mes</li>
  <li>Hogar: 18 euros al mes</li>
  <li>Comercio: 45 euros al mes</li>
</ul>
HTML

# Sigue funcionando al cerrar el terminal, pero no después de reiniciar la máquina.
nohup python3 -m http.server 8080 --directory ~/tarifas > ~/tarifas.log 2>&1 &
sleep 1
curl --fail --silent --show-error http://localhost:8080
