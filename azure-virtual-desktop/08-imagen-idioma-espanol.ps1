# Pone Windows 11 en espanol dentro de la imagen. Sirve para sesion unica y para multisesion.
# Se ejecuta como administrador mientras se construye la imagen y despues hay que reiniciar.
# Llega a los usuarios nuevos: quien ya tiene perfil conserva sus formatos, su teclado y el idioma que haya elegido.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$idioma = 'es-ES'

# Que Windows no borre el idioma por no usarse, ni lo toque mientras se instala
$ruta = 'HKLM:\SOFTWARE\Policies\Microsoft\Control Panel\International'
if (-not (Test-Path $ruta)) { New-Item $ruta -Force | Out-Null }
New-ItemProperty $ruta BlockCleanupOfUnusedPreinstalledLangPacks -Value 1 -PropertyType DWord -Force | Out-Null
$limpieza = @(
  @('\Microsoft\Windows\AppxDeploymentClient\', 'Pre-staged app cleanup'),
  @('\Microsoft\Windows\MUI\', 'LPRemove'),
  @('\Microsoft\Windows\LanguageComponentsInstaller\', 'Uninstallation')
)
$instalador = @(
  @('\Microsoft\Windows\LanguageComponentsInstaller\', 'Installation'),
  @('\Microsoft\Windows\LanguageComponentsInstaller\', 'ReconcileLanguageResources')
)
foreach ($t in $limpieza + $instalador) {
  Disable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue | Out-Null
}

try {
  # Descarga e instala el idioma, con reintentos
  foreach ($intento in 1..5) {
    try { Install-Language -Language $idioma -ErrorAction Stop | Out-Null; break }
    catch {
      "Intento ${intento}: $($_.Exception.Message)"
      if ($intento -eq 5) { throw }
      Start-Sleep -Seconds 30
    }
  }
  # Puede quedar a medias: con funciones del idioma, pero sin el paquete que traduce los menus
  $instalado = Get-InstalledLanguage -Language $idioma
  if (-not $instalado -or "$($instalado.LanguagePacks)" -eq 'None') { throw "No se ha instalado $idioma." }

  # Idioma de Windows, formatos, teclado y pais
  Set-SystemPreferredUILanguage -Language $idioma
  Set-WinSystemLocale -SystemLocale $idioma
  Set-Culture -CultureInfo $idioma
  $lista = New-WinUserLanguageList $idioma
  $lista.Add('en-US')
  Set-WinUserLanguageList $lista -Force
  Set-WinHomeLocation -GeoId 217

  # Copia esos ajustes a la pantalla de inicio de sesion y a los usuarios nuevos
  Copy-UserInternationalSettingsToSystem -WelcomeScreen $true -NewUser $true
}
finally {
  foreach ($t in $instalador) {
    Enable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue | Out-Null
  }
}
"Windows preparado en $idioma. Falta reiniciar."
