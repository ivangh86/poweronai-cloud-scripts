# Muestra si un host de sesión está listo para guardar los perfiles con FSLogix. Solo lee: no cambia nada.

$v = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
"Windows: $($v.DisplayVersion) $($v.CurrentBuild).$($v.UBR)"

$f = Get-Item 'C:\Program Files\FSLogix\Apps\frxsvc.exe' -ErrorAction SilentlyContinue
if ($f) { "FSLogix: $($f.VersionInfo.FileVersion)" } else { 'FSLogix: no instalado' }

Get-Service frxsvc, WinHttpAutoProxySvc, iphlpsvc -ErrorAction SilentlyContinue |
  ForEach-Object { "$($_.Name): $($_.Status)" }

# Si falta alguna clave, reg query da un error: es que ese ajuste no está puesto
reg query HKLM\SOFTWARE\FSLogix\Profiles
reg query HKLM\SYSTEM\CurrentControlSet\Control\Lsa\Kerberos\Parameters /v CloudKerberosTicketRetrievalEnabled
reg query HKLM\SOFTWARE\Policies\Microsoft\AzureADAccount /v LoadCredKeyFromProfile

$p = Get-MpPreference
"Procesos excluidos del antivirus: $($p.ExclusionProcess.Count)"
"Rutas excluidas del antivirus: $($p.ExclusionPath.Count)"
