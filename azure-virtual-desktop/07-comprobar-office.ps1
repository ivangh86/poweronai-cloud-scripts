# Muestra si Office, OneDrive y Teams estan listos en un host de Azure Virtual Desktop. Solo lee: no cambia nada.

$o = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
if ($o) { "Office: $($o.ProductReleaseIds) $($o.VersionToReport)" } else { 'Office: no instalado' }
"  Activacion compartida (1 = si): $($o.SharedComputerLicensing)"
$u = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate' -ErrorAction SilentlyContinue
"  Actualizaciones automaticas (0 = desactivadas): $($u.enableautomaticupdates)"

# Cada usuario que ha activado Office tiene aqui su licencia temporal
Get-ChildItem 'C:\Users' -Directory | ForEach-Object {
  $licencias = @(Get-ChildItem "$($_.FullName)\AppData\Local\Microsoft\Office\16.0\Licensing" -Recurse -File -ErrorAction SilentlyContinue).Count
  if ($licencias) { "  Licencia de $($_.Name): $licencias archivo(s)" }
}

$d = Get-Item 'C:\Program Files\Microsoft OneDrive\OneDrive.exe' -ErrorAction SilentlyContinue
if ($d) { "OneDrive por maquina: $($d.VersionInfo.ProductVersion)" } else { 'OneDrive por maquina: no instalado' }
$p = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\OneDrive' -ErrorAction SilentlyContinue
"  Inicio de sesion solo (1 = si): $($p.SilentAccountConfig)"
$r = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue
"  Arranca con Windows: $([bool]$r.OneDrive)"

$t = Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq 'MSTeams'
if ($t) { "Teams: $($t.Version)" } else { 'Teams: no esta en la imagen' }
$k = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Teams' -ErrorAction SilentlyContinue
"  Sabe que esta en Azure Virtual Desktop (1 = si): $($k.IsWVDEnvironment)"
"  Actualizacion automatica desactivada (1 = si): $($k.disableAutoUpdate)"
$c = Get-ChildItem 'C:\Program Files (x86)\Microsoft\TeamsMeetingAdd-in' -Directory -ErrorAction SilentlyContinue
"  Complemento de reuniones para Outlook: $($c.Name)"
