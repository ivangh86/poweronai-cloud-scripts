# Comprueba que la imagen lleva lo que tiene que llevar. No cambia nada.
# Se usa tres veces: en la maquina de prueba, como ultimo script de la plantilla y en el primer host nuevo.
# Si algo falta, termina con error: asi la compilacion se para y no se publica una version a medias.
$ErrorActionPreference = 'Stop'

# Archivos que tienen que existir
$archivos = @(
  "$env:ProgramFiles\Notepad++\notepad++.exe"
)

# Ajustes de la maquina: clave, nombre y valor
$maquina = @(
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'fEnableTimeZoneRedirection', 1),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services', 'MaxDisconnectionTime', 7200000),
  @('HKLM:\SOFTWARE\Policies\Microsoft\Windows\StorageSense', 'AllowStorageSenseGlobal', 0)
)

# Servicios que tienen que estar instalados. Por ejemplo: 'frxsvc', el de FSLogix
$servicios = @()

$script:fallos = 0
function Resultado($bien, $texto) {
  if ($bien) { "BIEN   $texto" } else { $script:fallos++; "FALTA  $texto" }
}

foreach ($a in $archivos) { Resultado (Test-Path $a) $a }
foreach ($m in $maquina) {
  $valor = (Get-ItemProperty $m[0] -ErrorAction SilentlyContinue).($m[1])
  Resultado ($null -ne $valor -and $valor -eq $m[2]) "$($m[1]): esperado $($m[2]), encontrado $valor"
}
foreach ($s in $servicios) { Resultado ([bool](Get-Service $s -ErrorAction SilentlyContinue)) "Servicio $s" }

if ($script:fallos) { "$($script:fallos) comprobaciones no se cumplen."; exit 1 }
'La imagen lleva todo lo esperado.'
