# Comprueba en un host recien creado que los ajustes han llegado con la imagen. Solo lee: no cambia nada.

# Cambia estos dos datos por los tuyos
$cuenta     = 'TU-CUENTA'
$aplicacion = 'C:\NorteLogistica\ventas-norte.html'

$w = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
"Equipo: $env:COMPUTERNAME"
"Windows: $($w.DisplayVersion) $($w.CurrentBuild).$($w.UBR)"
"Aplicacion de ventas: $(Test-Path $aplicacion)"

# Los dos ajustes de Kerberos tienen que valer 1. Si sale vacio, ese ajuste no esta puesto
$k = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\Kerberos\Parameters' -ErrorAction SilentlyContinue
"Kerberos de Entra: $($k.CloudKerberosTicketRetrievalEnabled)"
$c = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\AzureADAccount' -ErrorAction SilentlyContinue
"LoadCredKeyFromProfile: $($c.LoadCredKeyFromProfile)"

# FSLogix: 1 es activado, y detras va la carpeta de los perfiles
$f = Get-ItemProperty 'HKLM:\SOFTWARE\FSLogix\Profiles' -ErrorAction SilentlyContinue
"FSLogix: $($f.Enabled) en $($f.VHDLocations)"
"Puerto 445: $((Test-NetConnection "$cuenta.file.core.windows.net" -Port 445).TcpTestSucceeded)"

"Exclusiones de Defender: $((Get-MpPreference).ExclusionPath.Count)"
dsregcmd /status | Select-String 'AzureAdJoined'
