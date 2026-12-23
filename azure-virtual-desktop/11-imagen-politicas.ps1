# Plantilla para llevar politicas y ajustes del registro a la imagen.
# Para cambiarla, anade o quita lineas en las dos listas.
$ErrorActionPreference = 'Stop'

# Para toda la maquina: clave, nombre, tipo y valor
$maquina = @(
  # Usar la zona horaria del equipo desde el que se conecta cada persona
  @('HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'fEnableTimeZoneRedirection', 'REG_DWORD', 1),
  # Cerrar las sesiones desconectadas a las 2 horas (en milisegundos)
  @('HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'MaxDisconnectionTime', 'REG_DWORD', 7200000),
  # Desactivar el Sensor de almacenamiento
  @('HKLM\SOFTWARE\Policies\Microsoft\Windows\StorageSense', 'AllowStorageSenseGlobal', 'REG_DWORD', 0)
)

# Para cada usuario nuevo. Quien ya tiene perfil no lo recibe
$usuario = @(
  # Mostrar las extensiones de los archivos
  @('Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'HideFileExt', 'REG_DWORD', 0)
)

function Poner($clave, $nombre, $tipo, $valor) {
  reg.exe add $clave /v $nombre /t $tipo /d $valor /f | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "No se ha podido guardar $nombre en $clave" }
  "$clave\$nombre = $valor"
}

foreach ($a in $maquina) { Poner $a[0] $a[1] $a[2] $a[3] }

# El perfil predeterminado es el molde de los usuarios nuevos
reg.exe load HKLM\Nuevo C:\Users\Default\NTUSER.DAT | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido abrir el perfil predeterminado.' }
try {
  foreach ($a in $usuario) { Poner "HKLM\Nuevo\$($a[0])" $a[1] $a[2] $a[3] }
} finally {
  reg.exe unload HKLM\Nuevo | Out-Null
}
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido cerrar el perfil predeterminado.' }
'Ajustes guardados en la imagen.'
