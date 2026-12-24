# Microsoft 365 Apps en espanol dentro de la imagen de Azure Virtual Desktop.
# Si la imagen no trae Office (por ejemplo, Windows 11 Enterprise de sesion unica), lo instala con Teams.
# Si ya lo trae, solo le anade el espanol.
# Se ejecuta como administrador, despues del idioma de Windows y antes de configurar Office.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# 1: varias personas usan la misma maquina. 0: maquina personal, de una sola persona. Pon el mismo valor en 06
$compartido = 1

# La maquina compartida se actualiza con la imagen de cada mes; la personal, por su cuenta
$actualizar = if ($compartido) { 'FALSE' } else { 'TRUE' }

$carpeta = Join-Path $env:TEMP 'office'
New-Item $carpeta -ItemType Directory -Force | Out-Null

function Descargar($url, $nombre) {
  $archivo = Join-Path $carpeta $nombre
  Invoke-WebRequest $url -OutFile $archivo -UseBasicParsing
  $firma = Get-AuthenticodeSignature $archivo
  if ($firma.Status -ne 'Valid' -or $firma.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') {
    throw "La firma de $nombre no es valida."
  }
  $archivo
}

$clave = 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration'
$traiaOffice = (Get-ItemProperty $clave -ErrorAction SilentlyContinue).ProductReleaseIds -match 'O365'

if ($traiaOffice) {
  # Solo el idioma: usa la misma arquitectura y el mismo canal que el Office instalado.
  # De paso puede actualizar Office a la ultima version de ese canal
  $xml = @'
<Configuration>
  <Add>
    <Product ID="LanguagePack">
      <Language ID="es-es" />
    </Product>
  </Add>
  <Display Level="None" AcceptEULA="TRUE" />
</Configuration>
'@
} else {
  # Office completo. El primer idioma es el de los accesos directos y los menus del boton derecho
  $xml = @"
<Configuration>
  <Add OfficeClientEdition="64" Channel="MonthlyEnterprise">
    <Product ID="O365ProPlusRetail">
      <Language ID="es-es" />
      <Language ID="en-us" />
      <ExcludeApp ID="Groove" />
      <ExcludeApp ID="Lync" />
      <ExcludeApp ID="OneDrive" />
      <ExcludeApp ID="Teams" />
    </Product>
  </Add>
  <RemoveMSI />
  <Updates Enabled="$actualizar" />
  <Display Level="None" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
  <Property Name="SharedComputerLicensing" Value="$compartido" />
</Configuration>
"@
}
$configuracion = Join-Path $carpeta 'configuration.xml'
Set-Content $configuracion $xml -Encoding UTF8

# Herramienta de implementacion de Office
$setup = Descargar 'https://officecdn.microsoft.com/pr/wsus/setup.exe' 'setup.exe'
$p = Start-Process $setup "/configure `"$configuracion`"" -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "La instalacion de Office ha fallado: $($p.ExitCode)" }

# 3082 es la carpeta de los textos de Office en espanol de Espana. Root va con mayuscula por si "Ejecutar comando" lee la barra y la r como un salto
if (-not (Test-Path "$env:ProgramFiles\Microsoft Office\Root\Office16\3082")) { throw 'Office no ha quedado en espanol.' }

# Teams, para todos los usuarios. Se ejecuta aunque la imagen ya lo traiga, porque puede traer una version antigua
$teams = Descargar 'https://go.microsoft.com/fwlink/?linkid=2243204' 'teamsbootstrapper.exe'
$p = Start-Process $teams '-p' -Wait -PassThru
$paquete = Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'MSTeams'
if (-not $paquete) { throw "Teams no ha quedado instalado: $($p.ExitCode)" }
"Teams $($paquete.Version) - codigo del instalador: $($p.ExitCode)"

# Si algun archivo sigue en uso, no es motivo para parar la compilacion
Remove-Item $carpeta -Recurse -Force -ErrorAction SilentlyContinue
$office = Get-ItemProperty $clave
"Office $($office.VersionToReport) en espanol. Ya venia instalado: $([bool]$traiaOffice)"
