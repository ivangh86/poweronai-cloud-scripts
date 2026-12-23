# Guarda los perfiles de Azure Virtual Desktop en una carpeta de Azure Files, con FSLogix y Entra Kerberos.
# Se ejecuta como administrador en cada host de sesión. Después hay que reiniciar el host.

# CAMBIA ESTO: la ruta de tu carpeta. Es lo único que tienes que tocar.
$recurso = '\\TU-CUENTA.file.core.windows.net\perfiles'

if ($recurso -like '*TU-CUENTA*') { throw 'Cambia TU-CUENTA por el nombre de tu cuenta de almacenamiento.' }

# Comprobaciones: si algo falla aquí, el script se para sin haber cambiado nada
$apps = 'C:\Program Files\FSLogix\Apps'
if (-not (Test-Path "$apps\frxsvc.exe")) { throw 'FSLogix no esta instalado en este host.' }
$servidor = $recurso.Split('\')[2]
if (-not (Test-NetConnection $servidor -Port 445 -InformationLevel Quiet)) {
  throw "El host no llega a $servidor por el puerto 445. Revisa el nombre de la cuenta y la red."
}

# Si un ajuste del Registro falla, el script se para en vez de seguir
function reg {
  reg.exe @args
  if ($LASTEXITCODE -ne 0) { throw "No se ha podido guardar el ajuste: reg $args" }
}

# Vale de Kerberos de Microsoft Entra
reg add HKLM\SYSTEM\CurrentControlSet\Control\Lsa\Kerberos\Parameters /v CloudKerberosTicketRetrievalEnabled /t REG_DWORD /d 1 /f
reg add HKLM\Software\Policies\Microsoft\AzureADAccount /v LoadCredKeyFromProfile /t REG_DWORD /d 1 /f

# FSLogix. Ojo: DeleteLocalProfileWhenVHDShouldApply borra el perfil local del usuario cuando entra
$perfiles = 'HKLM\SOFTWARE\FSLogix\Profiles'
reg add $perfiles /v Enabled /t REG_DWORD /d 1 /f
reg add $perfiles /v VHDLocations /t REG_SZ /d $recurso /f
reg add $perfiles /v VolumeType /t REG_SZ /d vhdx /f
reg add $perfiles /v DeleteLocalProfileWhenVHDShouldApply /t REG_DWORD /d 1 /f
reg add $perfiles /v FlipFlopProfileDirectoryName /t REG_DWORD /d 1 /f

# Exclusiones del antivirus. En C:\Users, el asterisco vale por la carpeta de cada usuario
$rutas = "$apps\", 'C:\ProgramData\FSLogix\', "$apps\frxdrv.sys", "$apps\frxdrvvt.sys", "$apps\frxccd.sys",
  'C:\Users\*\AppData\Local\FSLogix\', 'C:\Users\*\AppData\Local\Temp\*\*.VHD*',
  '%WINDIR%\TEMP\*\*.VHD', '%WINDIR%\TEMP\*\*.VHDX'
foreach ($ext in 'VHD', 'VHDX') {
  $rutas += "$recurso\*\*.$ext"
  foreach ($fin in 'lock', 'meta', 'metadata') { $rutas += "$recurso\*\*.$ext.$fin" }
}
try {
  Add-MpPreference -ExclusionProcess "$apps\frxsvc.exe", "$apps\frxccds.exe" -ErrorAction Stop
  Add-MpPreference -ExclusionPath $rutas -ErrorAction Stop
} catch {
  throw "FSLogix esta configurado, pero faltan las exclusiones de Microsoft Defender: $($_.Exception.Message)"
}
'Listo: falta reiniciar.'
