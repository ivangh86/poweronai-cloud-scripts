# Plantilla para instalar una aplicacion dentro de la imagen. El ejemplo es Notepad++.
# Para otra aplicacion, cambia solo los datos de este bloque.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'  # sin barra de progreso, la descarga va mucho mas rapida

$nombre     = 'Notepad++'
$url        = 'https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.9.9.1/npp.8.9.9.1.Installer.x64.msi'
$huella     = 'e3b0607a092ce2604fbdac027db2c94915995e8e568ebd226f8c5493c2f61a80'  # SHA256 del instalador
$argumentos = 'ALLUSERS=1 NOUPDATER=1'                                             # MSI: propiedades; NOUPDATER quita el actualizador de Notepad++. EXE: su modo silencioso, por ejemplo /S
$comprobar  = "$env:ProgramFiles\Notepad++\Notepad++.exe"                          # archivo que tiene que existir al terminar

# Descarga el instalador y comprueba que es exactamente el que se probo
$tipo = [IO.Path]::GetExtension($url).ToLower()
$instalador = Join-Path $env:TEMP "instalador$tipo"
Invoke-WebRequest $url -OutFile $instalador -UseBasicParsing
$real = (Get-FileHash $instalador -Algorithm SHA256).Hash
if ($real -ne $huella) { throw "El instalador de $nombre no es el esperado. Huella: $real" }

# Instala sin ventanas ni preguntas
if ($tipo -eq '.msi') {
  $p = Start-Process msiexec.exe "/i `"$instalador`" /qn /norestart $argumentos" -Wait -PassThru
} else {
  $p = Start-Process $instalador $argumentos -Wait -PassThru
}
# 0: correcto. 3010: correcto, pero falta reiniciar
if ($p.ExitCode -notin 0, 3010) { throw "$nombre ha fallado con el codigo $($p.ExitCode)" }
if (-not (Test-Path $comprobar)) { throw "$nombre no ha quedado instalado: falta $comprobar" }

Remove-Item $instalador -Force -ErrorAction SilentlyContinue
"$nombre instalado: $((Get-Item $comprobar).VersionInfo.ProductVersion)"
if ($p.ExitCode -eq 3010) { 'Falta reiniciar: anade un reinicio despues de este paso.' }
