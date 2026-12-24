# Plantilla para llevar politicas y ajustes del registro a la imagen.
# Para cambiarla, anade o quita lineas en las dos listas.
$ErrorActionPreference = 'Stop'

# Para toda la maquina. Un ajuste por linea
$maquina = @(
  # Usar la zona horaria del equipo desde el que se conecta cada persona
  @{ clave = 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'; nombre = 'fEnableTimeZoneRedirection'; tipo = 'REG_DWORD'; valor = 1 }
  # Cerrar las sesiones desconectadas a las 2 horas (en milisegundos)
  @{ clave = 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'; nombre = 'MaxDisconnectionTime'; tipo = 'REG_DWORD'; valor = 7200000 }
  # Desactivar el Sensor de almacenamiento
  @{ clave = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\StorageSense'; nombre = 'AllowStorageSenseGlobal'; tipo = 'REG_DWORD'; valor = 0 }
)

# Para cada usuario nuevo. Quien ya tiene perfil no lo recibe
$usuario = @(
  # Mostrar las extensiones de los archivos
  @{ clave = 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; nombre = 'HideFileExt'; tipo = 'REG_DWORD'; valor = 0 }
)

function Poner($clave, $nombre, $tipo, $valor) {
  reg.exe add $clave /v $nombre /t $tipo /d $valor /f | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "No se ha podido guardar $nombre en $clave" }
  "$clave\$nombre = $valor"
}

foreach ($a in $maquina) { Poner $a.clave $a.nombre $a.tipo $a.valor }

# El perfil predeterminado es el molde de los usuarios nuevos
reg.exe load HKLM\Nuevo C:\Users\Default\NTUSER.DAT | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido abrir el perfil predeterminado.' }
try {
  foreach ($a in $usuario) { Poner "HKLM\Nuevo\$($a.clave)" $a.nombre $a.tipo $a.valor }
} finally {
  reg.exe unload HKLM\Nuevo | Out-Null
}
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido cerrar el perfil predeterminado.' }
'Ajustes guardados en la imagen.'
