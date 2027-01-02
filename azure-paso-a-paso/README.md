# Azure paso a paso: material

Los archivos que aparecen en la serie [Azure paso a paso](https://www.youtube.com/playlist?list=PLWHGQDVK-zK8), del canal [PowerOnAI Cloud](https://www.youtube.com/@PowerOnAICloud), listos para copiar.

| N.º | Archivo | Qué es | Vídeo |
|---|---|---|---|
| 1 | [Portal de partes](01-publicar-web/portal-partes) y su [zip](01-publicar-web/portal-partes.zip) | Una web en Python (Flask) con una lista y un formulario, para publicarla en Azure App Service | [Publica una web en Azure App Service sin administrar servidores](https://youtu.be/ODU8RAy_b_g) |
| 2 | [Partes en SQL](02-base-de-datos-sql/partes.sql) | Una tabla, diez filas y una consulta, para probar Azure SQL Database | [Una base de datos SQL gratis en Azure, y qué pasa al llegar al límite](https://youtu.be/2ODNG9Isd0o) |
| 3 | [Página de tarifas](03-maquina-virtual/tarifas.sh) | Una página mínima para probar una máquina virtual con Linux: la crea y la sirve en el puerto 8080, sin instalar nada | [Crea una máquina virtual en Azure sin abrirla a Internet](https://youtu.be/BKODH36HXio) |
| 4 | [Probar la conexión](04-reglas-de-red/probar-conexion.sh) | Pide la página de un servidor desde otra máquina de la red y espera cinco segundos, para saber si el tráfico llega | [¿Por qué no llego a mi servidor de Azure?](https://youtu.be/OeqCVr2sgm8) |
| 5 | [Comprobar la salida a Internet](05-salida-a-internet/comprobar-salida.sh) | Prueba si una máquina con Ubuntu o Debian sale a Internet y con qué dirección | [¿Por qué mi máquina de Azure no sale a Internet?](https://youtu.be/XK0lcbLLyJc) |
| 6 | [Comprobar actualizaciones](06-actualizar-servidores/comprobar-actualizaciones.sh) | Mira qué actualizaciones le faltan a una máquina virtual con Linux y, si se lo pides, las instala | [¿Quién actualiza mis servidores de Azure?](https://youtu.be/ZtzNc7MJp_s) |
| 7 | [Desasignar una máquina](07-apagar-sin-pagar/desasignar.sh) | Enseña el estado de tus máquinas y desasigna la que elijas, para dejar de pagar su procesador y su memoria | [He apagado mi máquina virtual de Azure y me siguen cobrando](https://youtu.be/jEHeFn23T0k) |
| 8 | [Fotos de partes](08-fotos-de-partes/fotos-partes.zip) y una [foto de sustitución](08-fotos-de-partes/sustituta/P-1001/toldo-granizo.jpg) | Ocho fotos generadas con IA, en una carpeta por parte, para probar Azure Storage; la novena tiene el mismo nombre que una de ellas, para probar a sobrescribirla | [¿Para qué sirve una cuenta de almacenamiento de Azure?](https://youtu.be/XmjqsVYgWEo) y [He borrado un archivo en Azure: ¿se puede recuperar?](https://youtu.be/2pNdXb6Jik8) |
| 9 | [Quién ha borrado qué](09-quien-ha-borrado/borrados.kql) | Consulta de Log Analytics: qué recursos se han borrado, cuándo y con qué cuenta | [¿Quién ha borrado mi recurso de Azure?](https://youtu.be/iVehKthqFLI) |
| 10 | [Calculadora para Container Apps](10-contenedor-a-cero/calculadora.yaml) | La configuración que cambia la imagen de muestra por una calculadora, con su programa dentro | [Publica un contenedor en Azure que no gasta si nadie lo usa](https://youtu.be/Mxgw9t4TFIQ) |
| 11 | Tres consultas: [qué ha fallado](11-buscar-el-fallo/que-ha-fallado.kql), [cuándo](11-buscar-el-fallo/cuando.kql) y [cuántas veces](11-buscar-el-fallo/cuantas-veces.kql) | Para buscar errores en los registros de Application Insights | [Tu web en Azure da error 500](https://youtu.be/sGvkaL3RF2w) |
| 12 | [Web y almacén en Bicep](12-web-con-bicep/main.bicep) | Un plan gratuito, una web y una cuenta de almacenamiento con su contenedor, en 41 líneas | [Monta todo otra vez en Azure sin hacer clic, con Bicep](https://youtu.be/jg_DSNPvui0) |
| 13 | [Enlace a un solo archivo](13-compartir-un-archivo/enlace.sh) | Crea un enlace de solo lectura que caduca, firmado con tu usuario, y anula los que se hayan escapado | [Comparte un archivo de Azure sin hacerlo público](https://youtu.be/w97CcQtUasU) |
| 14 | [Entrar en la base sin contraseña](14-sin-contrasenas/identidad.sql) | Da de alta tu web en Azure SQL con su identidad administrada y los permisos justos | [Quita las contraseñas de tu web en Azure](https://youtu.be/-0UjfWGewb0) |
| 15 | [Página de tarifas en dos servidores](15-dos-servidores/servidor.sh) | Deja la página como servicio en cada máquina, dice qué servidor te atiende y trae otra página que pregunta cada segundo | [¿Y si se cae un servidor? Reparte el trabajo entre dos en Azure](https://youtu.be/IIkZCwjAST8) |
| 16 | [Página de tarifas para un simulacro](16-simulacro/tarifas-servicio.sh) | Deja la página como servicio y apunta la hora cada minuto, para medir cuántos datos se pierden al restaurar | [Copia de seguridad de un servidor en Azure, y la prueba de que se restaura](https://youtu.be/VyHmQYHPMbA) y [Ensaya la caída de una región de Azure sin tocar tu servidor](https://youtu.be/hft-wTPCiyM) |
| 17 | [Qué mirar antes del día 30](17-cuenta-gratuita/dia-30.md) | Lista para empezar con la cuenta gratuita de Azure sin crear nada de pago, y comparación de las dos salidas al acabar los 30 días | [Azure gratis: qué puedes montar y qué pasa el día 30](https://youtu.be/J9kb9w5ev0Y) |

## Publicar el portal en App Service

1. En la aplicación web, crea la variable de entorno `SCM_DO_BUILD_DURING_DEPLOYMENT` con el valor `true`. Así Azure instala lo que pide `requirements.txt`.
2. Descarga `portal-partes.zip`: ábrelo aquí y pulsa **Download raw file**.
3. Abre Cloud Shell, sube el zip y cambia los dos valores en mayúsculas:

```bash
az webapp deploy --name TU-APLICACION --resource-group TU-GRUPO --src-path portal-partes.zip --type zip
```

El portal no pide contraseña: quien tenga la dirección ve la lista y puede añadir partes. Úsalo solo para probar, sin datos de personas reales. Los partes nuevos se pierden cuando la web se reinicia.

Si cambias el código, comprime lo que hay dentro de la carpeta, no la carpeta: `requirements.txt` tiene que quedar a la vista al abrir el zip.

Para probarlo antes en tu equipo:

```bash
cd portal-partes
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
flask run
```

## Probar la base de datos

Abre el editor de consultas de tu base en el portal, pega `partes.sql` y ejecuta cada bloque por separado: crear la tabla, cargar los datos y consultar.

## Probar la máquina virtual

Entra en el terminal de la máquina y pega `tarifas.sh` entero. Al final contesta con la página de tarifas. Sigue funcionando al cerrar el terminal, pero no después de reiniciar la máquina.

## Publicar la calculadora en Container Apps

Crea antes la aplicación en el portal con la imagen de inicio rápido. Después, en Cloud Shell, sube `calculadora.yaml` y cambia los dos valores en mayúsculas:

```bash
az containerapp update --name TU-APLICACION --resource-group TU-GRUPO --yaml calculadora.yaml
```

## Montar la web con Bicep

Cambia antes los nombres `app-ensayo-albora` y `stalboraensayo`: el del almacén es único en todo Azure. Sube `main.bicep` a Cloud Shell, crea un grupo de ensayo, mira qué cambiaría y aplícalo:

```bash
az group create -n TU-GRUPO -l spaincentral
az deployment group what-if -g TU-GRUPO -f main.bicep
az deployment group create -g TU-GRUPO -f main.bicep -c
```

## Compartir un solo archivo

Sube `enlace.sh` a Cloud Shell. Crea un enlace de solo lectura que caduca a los 15 minutos, o corta todos los que estén firmados con usuarios de esa cuenta:

```bash
bash enlace.sh crear TU-CUENTA TU-CONTENEDOR carpeta/archivo.jpg
bash enlace.sh anular TU-CUENTA TU-GRUPO
```

Necesitas un rol de datos en la cuenta, como «Lector de datos de Storage Blob».

## Quitar la contraseña de la base de datos

Activa la identidad de tu web, cambia `TU-WEB` en `identidad.sql` y pégalo en el editor de consultas de tu base. Para un secreto que no puedas quitar, guárdalo en Key Vault y pon en la variable de la web solo su dirección:

```text
@Microsoft.KeyVault(VaultName=TU-ALMACEN;SecretName=TU-SECRETO)
```

## Repartir el trabajo entre dos servidores

En cada máquina Ubuntu, abre «Ejecutar comando», elige `RunShellScript` y pega `servidor.sh` entero. Tiene que acabar en `active` y el nombre de la máquina. La página queda en el puerto 8080 y arranca sola al encender. Con el equilibrador delante, abre `/comprobar.html` para ver quién contesta cada segundo.

## Ensayar una recuperación

En una máquina Ubuntu, abre «Ejecutar comando», elige `RunShellScript` y pega `tarifas-servicio.sh` entero. Al final contesta con la página, que queda en el puerto 8080 y arranca sola al encender. Cada minuto se añade una línea a `latido.txt`: en la máquina recuperada, la última línea te dice hasta dónde llegan los datos.

```bash
tail -n 3 /srv/tarifas/latido.txt
```

El material se ofrece tal cual, sin garantía. [Volver a todas las series](../README.md).
