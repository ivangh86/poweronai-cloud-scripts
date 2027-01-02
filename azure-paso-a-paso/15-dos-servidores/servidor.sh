#!/bin/sh
# Pone la página de tarifas en marcha y la arranca sola con la máquina.
# Se pega en «Ejecutar comando» de cada servidor. No necesita Internet.
#
# Qué deja en el servidor:
#   /                la página de tarifas, que dice qué servidor te atiende
#   /comprobar.html  pregunta una vez por segundo y apunta quién contesta
#   tarifas.service  el servicio, que arranca solo al encender la máquina
#
# Tiene que acabar en «active» y el nombre de la máquina.
# Parar el servicio: systemctl stop tarifas. Arrancarlo otra vez: systemctl start tarifas

# Si había una página de prueba en el 8080, se cierra
pkill -f 'http.server 8080' || true

# Carpeta de la página y un archivo con el nombre de este servidor
mkdir -p /opt/tarifas
hostname > /opt/tarifas/servidor.txt

# La página de tarifas. «$(hostname)» se cambia aquí por el nombre del servidor
cat > /opt/tarifas/index.html <<HTML
<!doctype html>
<html lang="es">
<meta charset="utf-8">
<title>Tarifas</title>
<style>body{font:22px/1.5 system-ui;margin:48px;max-width:640px}b{color:#1d4ed8}</style>
<h1>Tarifas de Albora Seguros</h1>
<ul>
  <li>Auto: 32 euros al mes</li>
  <li>Hogar: 18 euros al mes</li>
  <li>Comercio: 45 euros al mes</li>
</ul>
<p>Te atiende <b>$(hostname)</b></p>
</html>
HTML

# La página de comprobación: da por perdida la petición que tarda más de 2 segundos
cat > /opt/tarifas/comprobar.html <<'HTML'
<!doctype html>
<html lang="es">
<meta charset="utf-8">
<title>¿Quién contesta?</title>
<style>body{font:22px/1.5 system-ui;margin:48px;max-width:640px}
li{display:flex;justify-content:space-between;border-top:1px solid #dcdfe6;padding:6px 0}
ol{list-style:none;padding:0}.no{color:#b42318;font-weight:700}</style>
<h1>¿Quién contesta?</h1>
<ol id="lista"></ol>
<script>
const lista = document.getElementById("lista");
async function preguntar() {
  const inicio = Date.now();
  let quien = "sin respuesta", clase = "no";
  try {
    const r = await fetch("servidor.txt?" + inicio, {cache: "no-store", signal: AbortSignal.timeout(2000)});
    if (r.ok) { quien = (await r.text()).trim(); clase = ""; }
  } catch {}
  const fila = document.createElement("li");
  fila.className = clase;
  fila.append(new Date(inicio).toLocaleTimeString("es-ES"), Object.assign(document.createElement("span"), {textContent: quien}));
  lista.prepend(fila);
  if (lista.children.length > 14) lista.lastChild.remove();
  setTimeout(preguntar, Math.max(0, 1000 - (Date.now() - inicio)));
}
preguntar();
</script>
</html>
HTML

# El servicio: un usuario sin privilegios sirve la carpeta con el Python de Ubuntu, en el puerto 8080
cat > /etc/systemd/system/tarifas.service <<'UNIT'
[Unit]
Description=Página de tarifas
After=network.target

[Service]
DynamicUser=yes
ExecStart=/usr/bin/python3 -m http.server 8080 --directory /opt/tarifas
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

# Permisos de lectura, y el servicio en marcha ahora y en cada arranque
chmod -R a+rX /opt/tarifas
systemctl daemon-reload
systemctl enable tarifas
systemctl restart tarifas

# Comprobación
sleep 2
systemctl is-active tarifas
curl -sS http://localhost:8080/servidor.txt
