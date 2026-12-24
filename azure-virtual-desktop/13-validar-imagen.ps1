# Comprueba que la imagen lleva lo que tiene que llevar. No cambia nada.
# Se usa tres veces: en la maquina de prueba, como ultimo script de la plantilla y en el primer host nuevo.
# Si algo falta, termina con error: asi la compilacion se para y no se publica una version a medias.
$ErrorActionPreference = 'Stop'

# Archivos que tienen que existir
# Notepad++.exe va con mayuscula a proposito: "Ejecutar comando" puede leer una barra seguida de n minuscula como un salto de linea
$archivos = @(
  "$env:ProgramFiles\Notepad++\Notepad++.exe"
)

# Ajustes de la maquina. Uno por linea, con el mismo valor que en 11-imagen-politicas.ps1
$maquina = @(
  @{ clave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'; nombre = 'fEnableTimeZoneRedirection'; valor = 1 }
  @{ clave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'; nombre = 'MaxDisconnectionTime'; valor = 7200000 }
  @{ clave = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\StorageSense'; nombre = 'AllowStorageSenseGlobal'; valor = 0 }
)

# Ajustes de los usuarios nuevos: se miran en el perfil predeterminado, que es su molde
$usuario = @(
  @{ clave = 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; nombre = 'HideFileExt'; valor = 0 }
)

# Servicios que tienen que estar instalados. Por ejemplo: 'frxsvc', el de FSLogix
$servicios = @()

$script:fallos = 0
function Resultado($bien, $texto) {
  if ($bien) { "BIEN   $texto" } else { $script:fallos++; "FALTA  $texto" }
}

foreach ($a in $archivos) { Resultado (Test-Path $a) $a }
foreach ($m in $maquina) {
  $valor = (Get-ItemProperty $m.clave -ErrorAction SilentlyContinue).($m.nombre)
  Resultado ($null -ne $valor -and $valor -eq $m.valor) "$($m.nombre): esperado $($m.valor), encontrado $(if ($null -eq $valor) { 'nada' } else { $valor })"
}
foreach ($s in $servicios) { Resultado ([bool](Get-Service $s -ErrorAction SilentlyContinue)) "Servicio $s" }

if ($usuario) {
  # Abre el registro del perfil predeterminado, lo lee y lo vuelve a cerrar
  reg.exe load HKLM\Revision C:\Users\Default\NTUSER.DAT | Out-Null
  if ($LASTEXITCODE -ne 0) { throw 'No se ha podido abrir el perfil predeterminado.' }
  try {
    foreach ($u in $usuario) {
      $valor = $null
      $clave = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("Revision\$($u.clave)")
      if ($clave) { $valor = $clave.GetValue($u.nombre); $clave.Close() }
      Resultado ($null -ne $valor -and $valor -eq $u.valor) "Usuarios nuevos, $($u.nombre): esperado $($u.valor), encontrado $(if ($null -eq $valor) { 'nada' } else { $valor })"
    }
  } finally {
    reg.exe unload HKLM\Revision | Out-Null
  }
  if ($LASTEXITCODE -ne 0) { throw 'No se ha podido cerrar el perfil predeterminado.' }
}

if ($script:fallos) { "$($script:fallos) comprobaciones no se cumplen."; exit 1 }
'La imagen lleva todo lo esperado.'
