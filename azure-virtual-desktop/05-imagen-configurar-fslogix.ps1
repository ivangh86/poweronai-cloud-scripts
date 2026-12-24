# Deja FSLogix configurado dentro de la imagen de Azure Virtual Desktop.
# Se ejecuta como administrador mientras se construye la imagen. El vale de Kerberos lo pone el script integrado.
$ErrorActionPreference = 'Stop'

# CAMBIA ESTO: la ruta de tu carpeta. Es lo unico que tienes que tocar.
$recurso = '\\TU-CUENTA.file.core.windows.net\perfiles'

if ($recurso -like '*TU-CUENTA*') { throw 'Cambia TU-CUENTA por el nombre de tu cuenta de almacenamiento.' }

# FSLogix. Ojo: DeleteLocalProfileWhenVHDShouldApply borra el perfil local del usuario cuando entra
$perfiles = 'HKLM:\SOFTWARE\FSLogix\Profiles'
if (-not (Test-Path $perfiles)) { New-Item $perfiles -Force | Out-Null }
New-ItemProperty $perfiles Enabled -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty $perfiles VHDLocations -Value $recurso -PropertyType String -Force | Out-Null
New-ItemProperty $perfiles VolumeType -Value vhdx -PropertyType String -Force | Out-Null
New-ItemProperty $perfiles DeleteLocalProfileWhenVHDShouldApply -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty $perfiles FlipFlopProfileDirectoryName -Value 1 -PropertyType DWord -Force | Out-Null

# Exclusiones del antivirus. En C:\Users, el asterisco vale por la carpeta de cada usuario
$apps = 'C:\Program Files\FSLogix\Apps'
Add-MpPreference -ExclusionProcess "$apps\frxsvc.exe", "$apps\frxccds.exe"
$rutas = "$apps\", 'C:\ProgramData\FSLogix\', "$apps\frxdrv.sys", "$apps\frxdrvvt.sys", "$apps\frxccd.sys",
  'C:\Users\*\AppData\Local\FSLogix\', 'C:\Users\*\AppData\Local\Temp\*\*.VHD*',
  '%WINDIR%\TEMP\*\*.VHD', '%WINDIR%\TEMP\*\*.VHDX'
foreach ($ext in 'VHD', 'VHDX') {
  $rutas += "$recurso\*\*.$ext"
  foreach ($fin in 'lock', 'meta', 'metadata') { $rutas += "$recurso\*\*.$ext.$fin" }
}
Add-MpPreference -ExclusionPath $rutas
'FSLogix configurado en la imagen.'
