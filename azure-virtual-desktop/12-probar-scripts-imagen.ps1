# Prueba los scripts de la imagen en una maquina de usar y tirar, antes de compilar.
# Usalo con "Ejecutar comando" en una maquina nueva, creada con la misma imagen de partida que la plantilla.
# Los ejecuta en orden, como sistema y sin ventanas, y se para en el primero que falle, igual que la compilacion.
# NO lo uses en un host con usuarios: instala y cambia todo lo que digan los scripts.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Direcciones de tus scripts, en el mismo orden que en la plantilla
$scripts = @(
  'https://raw.githubusercontent.com/ivangh86/poweronai-cloud-scripts/main/azure-virtual-desktop/10-imagen-instalar-app.ps1'
  'https://raw.githubusercontent.com/ivangh86/poweronai-cloud-scripts/main/azure-virtual-desktop/11-imagen-politicas.ps1'
)

# Si estan en un contenedor privado, asigna a la maquina la identidad de la plantilla.
# Si la maquina tiene mas de una identidad, escribe aqui el id. de cliente de la que tiene permiso.
$idCliente = ''

$carpeta = "C:\PruebaImagen\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item $carpeta -ItemType Directory -Force | Out-Null

# Permiso para leer el contenedor privado, sin claves escritas en ningun sitio
$cabeceras = @{}
if ($scripts -match '\.blob\.core\.windows\.net/') {
  $token = 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F'
  if ($idCliente) { $token += "&client_id=$idCliente" }
  $cabeceras = @{
    Authorization  = "Bearer $((Invoke-RestMethod $token -Headers @{ Metadata = 'true' }).access_token)"
    'x-ms-version' = '2021-08-06'
  }
}

# Primero descarga todos y revisa que esten bien escritos
$n = 0
$pasos = foreach ($url in $scripts) {
  $n++
  $archivo = Join-Path $carpeta ('{0:00}-{1}' -f $n, ([uri]$url).Segments[-1])
  if ($url -match '^https://[^/]+\.blob\.core\.windows\.net/') {
    Invoke-WebRequest $url -OutFile $archivo -Headers $cabeceras -UseBasicParsing
  } else {
    Invoke-WebRequest $url -OutFile $archivo -UseBasicParsing
  }
  $errores = $null
  [Management.Automation.Language.Parser]::ParseFile($archivo, [ref]$null, [ref]$errores) | Out-Null
  if ($errores) { throw "$(Split-Path $archivo -Leaf), linea $($errores[0].Extent.StartLineNumber): $($errores[0].Message)" }
  $archivo
}

# Despues los ejecuta, uno a uno. Como en la compilacion, cuenta el codigo con el que termina cada uno
foreach ($archivo in $pasos) {
  $inicio = Get-Date
  $p = Start-Process powershell.exe "-NoProfile -NonInteractive -ExecutionPolicy Bypass -Command `"& '$archivo'; exit `$LASTEXITCODE`"" -Wait -PassThru -WindowStyle Hidden `
    -RedirectStandardOutput "$archivo.log" -RedirectStandardError "$archivo.err"
  $minutos = [math]::Round(((Get-Date) - $inicio).TotalMinutes, 1)
  if ($p.ExitCode -ne 0) {
    "FALLA  $(Split-Path $archivo -Leaf)  codigo $($p.ExitCode)  $minutos min"
    Get-Content "$archivo.log" -Tail 10
    Get-Content "$archivo.err" -Tail 15
    "Registro completo en $carpeta"
    exit 1
  }
  "BIEN   $(Split-Path $archivo -Leaf)  $minutos min"
  # Si el script habla de reiniciar, se ensena aqui: en la plantilla hay que marcar "Agregar reinicio" en ese paso
  Get-Content "$archivo.log" | Where-Object { $_ -match 'reinici|restart|reboot' } | ForEach-Object { "AVISO  $_" }
}
"Todos los scripts han terminado bien. Reinicia la maquina y ejecuta 13-validar-imagen.ps1. Registros en $carpeta"
