# AzaelJr Debloat - otimizacao Windows 11
# Pensou em formatar? Nao formata. Chama o Azael Jr.
param([switch]$WhatIf, [switch]$SemPontoRestauracao)

$ErrorActionPreference = 'Continue'
$Host.UI.RawUI.BackgroundColor = 'Black'
$Host.UI.RawUI.ForegroundColor = 'Red'
Clear-Host

function Titulo($t) { Write-Host ""; Write-Host "== $t ==" -ForegroundColor Red }
function Feito($t) { Write-Host "[ok] $t" -ForegroundColor DarkRed }

Write-Host "==================================================" -ForegroundColor Red
Write-Host "  AZAEL JR - DEBLOAT WINDOWS 11" -ForegroundColor Red
Write-Host "  Pensou em formatar? Nao formata. Chama o Azael Jr." -ForegroundColor DarkRed
Write-Host "==================================================" -ForegroundColor Red

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
  Write-Host "Execute como Administrador." -ForegroundColor Yellow
  Read-Host "Enter para sair"; exit 1
}
if ($WhatIf) { Write-Host "MODO SIMULACAO (-WhatIf): nada sera aplicado." -ForegroundColor Yellow }

function Aplicar($descricao, [scriptblock]$acao) {
  if ($WhatIf) { Write-Host "[simulacao] $descricao" -ForegroundColor DarkGray; return }
  try { & $acao; Feito $descricao } catch { Write-Host "[falhou] $descricao" -ForegroundColor Yellow }
}

if (-not $SemPontoRestauracao) {
  Titulo "Ponto de restauracao"
  Aplicar "Criar ponto de restauracao" {
    Enable-ComputerRestore -Drive $env:SystemDrive -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description 'Antes AzaelJr Debloat' -RestorePointType MODIFY_SETTINGS -ErrorAction SilentlyContinue
  }
}

Titulo "Energia: desempenho maximo"
Aplicar "Plano desempenho maximo" {
  powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null
  powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61 | Out-Null
  powercfg /change standby-timeout-ac 0 | Out-Null
  powercfg /change monitor-timeout-ac 15 | Out-Null
  powercfg /hibernate off | Out-Null
}

Titulo "Visual: leve, vermelho/preto"
Aplicar "Efeitos visuais em desempenho" {
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' VisualFXSetting 2
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' EnableTransparency 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' AppsUseLightTheme 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' SystemUsesLightTheme 0
  # Cor de destaque vermelha
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\DWM' AccentColor 0xff0000c8 -ErrorAction SilentlyContinue
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent' AccentColorMenu 0xff0000c8 -ErrorAction SilentlyContinue
}

Titulo "Privacidade, anuncios e sugestoes"
Aplicar "Desligar sugestoes e telemetria" {
  $cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
  'SubscribedContent-338393Enabled','SubscribedContent-353694Enabled','SubscribedContent-353696Enabled','SilentInstalledAppsEnabled' | ForEach-Object {
    Set-ItemProperty $cdm $_ 0 -ErrorAction SilentlyContinue
  }
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' Enabled 0 -ErrorAction SilentlyContinue
  New-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' -Force | Out-Null
  Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' AllowTelemetry 1
}

Titulo "Barra de tarefas e segundo plano"
Aplicar "Sem widgets, pesquisa limpa, sem segundo plano" {
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' TaskbarDa 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' SearchboxTaskbarMode 1
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' ShowTaskViewButton 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' GlobalUserDisabled 1
}

Titulo "Remover bloatware"
$apps = 'Microsoft.BingNews','Microsoft.BingWeather','Microsoft.GetHelp','Microsoft.Getstarted',
  'Microsoft.MicrosoftOfficeHub','Microsoft.MicrosoftSolitaireCollection','Microsoft.People',
  'Microsoft.Todos','Microsoft.WindowsFeedbackHub','Microsoft.WindowsMaps','Microsoft.YourPhone',
  'Microsoft.ZuneMusic','Microsoft.ZuneVideo','Clipchamp.Clipchamp','MicrosoftTeams','MSTeams',
  'SpotifyAB.SpotifyMusic'
foreach ($app in $apps) {
  Aplicar "Remover $app" { Get-AppxPackage -Name $app | Remove-AppxPackage -ErrorAction SilentlyContinue }
}

Titulo "Limpeza"
Aplicar "Temporarios" {
  Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item 'C:\Windows\Temp\*' -Recurse -Force -ErrorAction SilentlyContinue
}

Titulo "Servicos seguros"
foreach ($svc in 'DiagTrack','dmwappushservice','MapsBroker','RetailDemo') {
  Aplicar "Desativar $svc" { Set-Service $svc -StartupType Disabled -ErrorAction SilentlyContinue }
}

Titulo "Comandos de desempenho e reparo"
# powercfg -h off ja aplicado na secao de energia (hibernacao desligada)
Aplicar "Limpeza de disco (cleanmgr /sagerun:1)" { cleanmgr /sagerun:1 | Out-Null }
Aplicar "Relogio da plataforma (bcdedit useplatformclock)" { bcdedit /set useplatformclock true | Out-Null }
Aplicar "Verificar arquivos do sistema (sfc /scannow)" { sfc /scannow }
Aplicar "Tarefas de ociosidade (ProcessIdleTasks)" { Start-Process Rundll32.exe -ArgumentList 'advapi32.dll,ProcessIdleTasks' -Wait }
Aplicar "Redefinir Winsock (netsh winsock reset)" { netsh winsock reset | Out-Null }
Aplicar "Reparar imagem do Windows (DISM restorehealth)" { dism /online /cleanup-image /restorehealth }
Aplicar "Otimizar unidade C: (defrag /O)" { defrag C: /O }

Write-Host ""
Write-Host "Pronto. Reinicie para aplicar tudo." -ForegroundColor Red
Write-Host "Pensou em formatar? Nao formata. Chama o Azael Jr." -ForegroundColor DarkRed
if (-not $WhatIf) { Read-Host "Enter para sair" }
