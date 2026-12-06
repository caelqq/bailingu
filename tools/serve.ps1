# Serves build/web on http://localhost:8765 in the background and prints the process id.
param([int]$Port = 8765)
$dir = Join-Path (Split-Path $PSScriptRoot -Parent) 'build\web'
(Start-Process python -ArgumentList '-m','http.server',"$Port",'--directory',$dir -WindowStyle Hidden -PassThru).Id
