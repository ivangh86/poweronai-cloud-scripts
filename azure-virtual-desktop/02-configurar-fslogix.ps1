# Guarda los perfiles de Azure Virtual Desktop en una carpeta de Azure Files, con FSLogix y Entra Kerberos.
# Se ejecuta como administrador en cada host de sesión. Después hay que reiniciar el host.

# CAMBIA ESTO: la ruta de tu carpeta. Es lo único que tienes que tocar.
$recurso = '\\TU-CUENTA.file.core.windows.net\perfiles'

if ($recurso -like '*TU-CUENTA*') { throw 'Cambia TU-CUENTA por el nombre de tu cuenta de almacenamiento.' }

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

# Exclusiones del antivirus
$apps = 'C:\Program Files\FSLogix\Apps'
Add-MpPreference -ExclusionProcess "$apps\frxsvc.exe", "$apps\frxccds.exe"
$rutas = "$apps\", 'C:\ProgramData\FSLogix\', "$apps\frxdrv.sys", "$apps\frxdrvvt.sys", "$apps\frxccd.sys",
  '%TEMP%\*\*.VHD', '%TEMP%\*\*.VHDX', '%WINDIR%\TEMP\*\*.VHD', '%WINDIR%\TEMP\*\*.VHDX'
foreach ($ext in 'VHD', 'VHDX') {
  $rutas += "$recurso\*\*.$ext"
  foreach ($fin in 'lock', 'meta', 'metadata') { $rutas += "$recurso\*\*.$ext.$fin" }
}
Add-MpPreference -ExclusionPath $rutas
'Listo: falta reiniciar.'
