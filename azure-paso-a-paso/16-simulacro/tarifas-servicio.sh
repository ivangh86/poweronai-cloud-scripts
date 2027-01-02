#!/usr/bin/env bash
# Instala la página de tarifas como servicio: arranca sola al encender la máquina.
# Apunta la hora cada minuto en latido.txt; sirve para medir cuántos datos se pierden en un simulacro.
# Se ejecuta como administrador. No necesita Internet.
set -euo pipefail

mkdir -p /srv/tarifas
cat > /srv/tarifas/index.html <<'HTML'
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

cat > /etc/systemd/system/tarifas.service <<'UNIT'
[Unit]
Description=Pagina de tarifas
After=network.target
[Service]
ExecStart=/usr/bin/python3 -m http.server 8080 --directory /srv/tarifas
Restart=always
DynamicUser=yes
[Install]
WantedBy=multi-user.target
UNIT

cat > /etc/cron.d/latido <<'CRON'
* * * * * root [ -d /srv/tarifas ] && date -u '+\%H:\%M UTC' >> /srv/tarifas/latido.txt && sync
CRON

systemctl daemon-reload
systemctl enable tarifas
systemctl restart tarifas
sleep 2
curl --fail --silent --show-error http://localhost:8080
