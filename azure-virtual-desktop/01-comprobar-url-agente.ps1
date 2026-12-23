# Comprueba si un host de sesión llega a las direcciones que necesita Azure Virtual Desktop. Solo lee: no cambia nada.
# Usa la herramienta de Microsoft que viene con el agente (WVDAgentUrlTool.exe).

$agente = Get-ChildItem 'C:\Program Files\Microsoft RDInfra' -Directory -Filter 'RDAgent_*' |
  Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $agente) { throw 'No se encuentra el agente de Azure Virtual Desktop en este equipo.' }

Set-Location $agente.FullName
.\WVDAgentUrlTool.exe
