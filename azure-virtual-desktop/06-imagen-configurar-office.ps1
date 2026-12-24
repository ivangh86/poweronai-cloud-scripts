# Ajusta Office, OneDrive y Teams dentro de la imagen de Azure Virtual Desktop.
# Se ejecuta como administrador mientras se construye la imagen. Office, OneDrive y Teams ya vienen instalados.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# 1: varias personas usan la misma maquina. 0: maquina personal, de una sola persona. Pon el mismo valor en 09
$compartido = 1

# Opcional: identificador del inquilino, para llevar Escritorio, Documentos e Imagenes a OneDrive
$inquilino = ''

function Poner($clave, $nombre, $valor, $tipo = 'DWord') {
  if (-not (Test-Path $clave)) { New-Item $clave -Force | Out-Null }
  New-ItemProperty $clave $nombre -Value $valor -PropertyType $tipo -Force | Out-Null
}

# Que trae la imagen antes de tocar nada (queda en el registro de la compilacion)
$antes = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
"Office: $($antes.ProductReleaseIds) $($antes.VersionToReport) - canal $($antes.CDNBaseUrl)"
"Activacion compartida: $($antes.SharedComputerLicensing) - actualizaciones: $($antes.UpdatesEnabled)"
"OneDrive por maquina: $(Test-Path "$env:ProgramFiles\Microsoft OneDrive\OneDrive.exe")"
"Teams: $((Get-AppxPackage -AllUsers MSTeams).Version)"
"Clave de Teams para AVD: $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Teams' -ErrorAction SilentlyContinue).IsWVDEnvironment)"
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' |
  Where-Object DisplayName -match 'WebRTC|Teams Meeting|Visual C\+\+|OneDrive|FSLogix' |
  ForEach-Object { "Instalado: $($_.DisplayName) $($_.DisplayVersion)" }

# Office, maquina compartida: activacion para equipos compartidos y sin actualizaciones automaticas.
# Maquina personal: activacion normal, y las actualizaciones siguen como las dejo la instalacion,
# porque esa maquina no se sustituye cada mes por una con la imagen nueva.
$office = 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration'
if (-not (Test-Path $office)) { throw 'Esta imagen no trae Microsoft 365 Apps.' }
if ($compartido) {
  Poner $office SharedComputerLicensing '1' String
  $avisos = 'HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate'
  Poner $avisos enableautomaticupdates 0
  Poner $avisos hideupdatenotifications 1
  Poner $avisos hideenabledisableupdates 1
} else {
  Poner $office SharedComputerLicensing '0' String
}

# Outlook: un mes de correo y de calendario en la cache de cada usuario nuevo.
# Quien ya tiene perfil conserva su ajuste: para esos usuarios, aplicalo con una directiva o con Intune.
reg load HKLM\Nuevo C:\Users\Default\NTUSER.DAT | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido abrir el perfil predeterminado.' }
$cache = 'HKLM\Nuevo\SOFTWARE\Policies\Microsoft\office\16.0\outlook\cached mode'
foreach ($ajuste in 'enable', 'syncwindowsetting', 'CalendarSyncWindowSetting', 'CalendarSyncWindowSettingMonths') {
  reg add $cache /v $ajuste /t REG_DWORD /d 1 /f | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "No se ha podido guardar $ajuste." }
}
reg unload HKLM\Nuevo | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'No se ha podido cerrar el perfil predeterminado.' }

# OneDrive: por maquina, arranca con Windows e inicia sesion solo
$onedrive = "$env:ProgramFiles\Microsoft OneDrive\OneDrive.exe"
if (-not (Test-Path $onedrive)) {
  $instalador = "$env:TEMP\OneDriveSetup.exe"
  Invoke-WebRequest 'https://go.microsoft.com/fwlink/?linkid=844652' -OutFile $instalador -UseBasicParsing
  Start-Process $instalador '/allusers /silent' -Wait
  if (-not (Test-Path $onedrive)) { throw 'OneDrive no ha quedado instalado por maquina.' }
}
Poner 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' OneDrive "`"$onedrive`" /background" String
Poner 'HKLM:\SOFTWARE\Policies\Microsoft\OneDrive' SilentAccountConfig 1
if ($inquilino) { Poner 'HKLM:\SOFTWARE\Policies\Microsoft\OneDrive' KFMSilentOptIn $inquilino String }

# Teams: se identifica como Azure Virtual Desktop. En una maquina compartida se actualiza con la imagen
if (-not (Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'MSTeams')) { throw 'Teams no esta en la imagen.' }
$teams = 'HKLM:\SOFTWARE\Microsoft\Teams'
Poner $teams IsWVDEnvironment 1
if ($compartido) {
  Poner $teams disableAutoUpdate 1

  # Complemento de reuniones de Teams para Outlook: sin actualizacion automatica hay que instalarlo aqui.
  # En una maquina personal lo instala y lo actualiza el propio Teams.
  $paquete = (Get-AppxPackage -AllUsers MSTeams | Sort-Object { [version]$_.Version } | Select-Object -Last 1).InstallLocation
  if (-not $paquete) { throw 'No se encuentra la carpeta de Teams.' }
  $msi = "$paquete\MicrosoftTeamsMeetingAddinInstaller.msi"
  $version = (Get-AppLockerFileInformation -Path $msi).Publisher.BinaryVersion
  $destino = "${env:ProgramFiles(x86)}\Microsoft\TeamsMeetingAdd-in\$version\"
  if (-not (Test-Path $destino)) {
    $p = Start-Process msiexec.exe "/i `"$msi`" ALLUSERS=1 /qn /norestart TARGETDIR=`"$destino`"" -Wait -PassThru
    if ($p.ExitCode -notin 0, 3010) { throw "El complemento de reuniones ha fallado: $($p.ExitCode)" }
  }
}
"Office, OneDrive y Teams configurados en la imagen. Maquina $(if ($compartido) { 'compartida' } else { 'personal' })."
