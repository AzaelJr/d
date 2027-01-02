# AzaelJr Debloat - otimizacao Windows 11
# Pensou em formatar? Nao formata. Chama o Azael Jr.
param([switch]$WhatIf, [switch]$SemPontoRestauracao, [string]$Modo = '')

$ErrorActionPreference = 'Continue'
try { $Host.UI.RawUI.BackgroundColor = 'Black'; $Host.UI.RawUI.ForegroundColor = 'Red' } catch {}
try { Clear-Host } catch {}
if ($Modo -notin @('Conservador','Jogos','Completo')) { $Modo = '' }

$script:Log = @()
function Titulo($t) { Write-Host ""; Write-Host "== $t ==" -ForegroundColor Red; $script:Log += "`n== $t ==" }
function Feito($t) { Write-Host "[ok] $t" -ForegroundColor DarkRed; $script:Log += "[ok] $t" }
function Falhou($t) { Write-Host "[falhou] $t" -ForegroundColor Yellow; $script:Log += "[falhou] $t" }

# O mago em DOS
$mago = @'
                  /\
                 /  \
                / /\ \
               / /  \ \
              / / /\ \ \
             /_/ /  \ \_\
                / /\ \
               / /  \ \
              | | () | |
              | |    | |
             /  |    |  \
            /   |    |   \
           |  __|    |__  |
           | |  |    |  | |
            \ \ |    | / /
             \ \|    |/ /
              | |    | |
              | |    | |
             /| |    | |\
            / | |    | | \
           *  | |    | |  *
              |_|    |_|
'@
Write-Host $mago -ForegroundColor Red
Write-Host "==================================================" -ForegroundColor Red
Write-Host "  AZAEL JR - DEBLOAT WINDOWS 11" -ForegroundColor Red
Write-Host "  Pensou em formatar? Nao formata. Chama o Azael Jr." -ForegroundColor DarkRed
Write-Host "==================================================" -ForegroundColor Red

try { $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) } catch { $admin = $false }
if (-not $admin) { Write-Host "Execute como Administrador." -ForegroundColor Yellow; Read-Host "Enter para sair"; exit 1 }
if ($WhatIf) { Write-Host "MODO SIMULACAO (-WhatIf): nada sera aplicado." -ForegroundColor Yellow }

if (-not $Modo) {
  Write-Host ""
  Write-Host "Escolha o modo:" -ForegroundColor Red
  Write-Host "  1) Conservador - limpeza, privacidade e visual leve"
  Write-Host "  2) Jogos       - conservador + desempenho pra jogos (padrao PC gamer)"
  Write-Host "  3) Completo    - jogos + rede completa e reparo do Windows"
  $escolha = Read-Host "Digite 1, 2 ou 3 (Enter = 2)"
  $Modo = switch ($escolha) { '1' {'Conservador'} '3' {'Completo'} default {'Jogos'} }
}
Write-Host "Modo: $Modo" -ForegroundColor Red
$script:Log += "Modo: $Modo - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

function Aplicar($descricao, [scriptblock]$acao) {
  if ($WhatIf) { Write-Host "[simulacao] $descricao" -ForegroundColor DarkGray; $script:Log += "[simulacao] $descricao"; return }
  try { & $acao; Feito $descricao } catch { Falhou $descricao }
}

if (-not $SemPontoRestauracao) {
  Titulo "Ponto de restauracao"
  if ($WhatIf) { Write-Host "[simulacao] Criar ponto de restauracao" -ForegroundColor DarkGray }
  else {
    try {
      Enable-ComputerRestore -Drive $env:SystemDrive -ErrorAction SilentlyContinue
      Checkpoint-Computer -Description 'Antes AzaelJr Debloat' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
      Feito "Ponto de restauracao criado"
    } catch { Falhou "Ponto de restauracao NAO criado (protecao desligada ou limite de 24h) - seguindo mesmo assim" }
  }
}

Titulo "Energia: desempenho maximo"
Aplicar "Plano desempenho maximo" {
  $saida = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61
  if ($saida -match '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}') {
    powercfg /setactive $Matches[0] | Out-Null
  }
  powercfg /change standby-timeout-ac 0 | Out-Null
  powercfg /change monitor-timeout-ac 15 | Out-Null
  powercfg /hibernate off | Out-Null
  # Core parking desligado e USB sem suspensao seletiva
  powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100 | Out-Null
  powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
  powercfg /setactive SCHEME_CURRENT | Out-Null
}

Titulo "Visual: leve, vermelho/preto"
Aplicar "Efeitos visuais em desempenho" {
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' VisualFXSetting 2
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' EnableTransparency 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' AppsUseLightTheme 0
  Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' SystemUsesLightTheme 0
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
$provisionados = @()
if (-not $WhatIf) { try { $provisionados = Get-AppxProvisionedPackage -Online } catch {} }
foreach ($app in $apps) {
  Aplicar "Remover $app" {
    Get-AppxPackage -Name $app | Remove-AppxPackage -ErrorAction SilentlyContinue
    $provisionados | Where-Object DisplayName -eq $app | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
  }
}

Titulo "Limpeza"
Aplicar "Temporarios" {
  Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item 'C:\Windows\Temp\*' -Recurse -Force -ErrorAction SilentlyContinue
}
Aplicar "Limpeza de disco (cleanmgr preset 1)" {
  $chaves = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
  Get-ChildItem $chaves | ForEach-Object { Set-ItemProperty $_.PsPath StateFlags0001 2 -ErrorAction SilentlyContinue }
  cleanmgr /sagerun:1 | Out-Null
}

Titulo "Servicos seguros"
$servicos = @('DiagTrack','dmwappushservice','MapsBroker','RetailDemo')
if ($Modo -ne 'Conservador') { $servicos += @('SysMain','WSearch') }
foreach ($svc in $servicos) {
  Aplicar "Desativar $svc" { Set-Service $svc -StartupType Disabled -ErrorAction SilentlyContinue }
}

if ($Modo -ne 'Conservador') {
  Titulo "Jogos: desempenho e latencia"
  Aplicar "Modo de Jogo ligado, Game Bar sem gravacao em segundo plano" {
    New-Item 'HKCU:\Software\Microsoft\GameBar' -Force | Out-Null
    Set-ItemProperty 'HKCU:\Software\Microsoft\GameBar' AutoGameModeEnabled 1 -ErrorAction SilentlyContinue
    Set-ItemProperty 'HKCU:\Software\Microsoft\GameBar' AllowAutoGameMode 1 -ErrorAction SilentlyContinue
    Set-ItemProperty 'HKCU:\System\GameConfigStore' GameDVR_Enabled 0 -ErrorAction SilentlyContinue
    New-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' -Force | Out-Null
    Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' AppCaptureEnabled 0 -ErrorAction SilentlyContinue
  }
  Aplicar "HAGS: agendamento de GPU por hardware" {
    Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' HwSchMode 2 -ErrorAction SilentlyContinue
  }
  Aplicar "Mouse sem aceleracao (precisao aprimorada off)" {
    Set-ItemProperty 'HKCU:\Control Panel\Mouse' MouseSpeed 0
    Set-ItemProperty 'HKCU:\Control Panel\Mouse' MouseThreshold1 0
    Set-ItemProperty 'HKCU:\Control Panel\Mouse' MouseThreshold2 0
  }
  Aplicar "Tela cheia sem otimizacao forcada e prioridade de GPU" {
    Set-ItemProperty 'HKCU:\System\GameConfigStore' GameDVR_FSEBehaviorMode 2 -ErrorAction SilentlyContinue
    Set-ItemProperty 'HKCU:\System\GameConfigStore' GameDVR_HonorUserFSEBehaviorMode 1 -ErrorAction SilentlyContinue
    $perfil = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games'
    Set-ItemProperty $perfil 'GPU Priority' 8 -ErrorAction SilentlyContinue
    Set-ItemProperty $perfil Priority 6 -ErrorAction SilentlyContinue
    Set-ItemProperty $perfil 'Scheduling Category' 'High' -ErrorAction SilentlyContinue
  }

  Titulo "Rede: DNS Cloudflare, QoS, latencia"
  Aplicar "DNS Cloudflare nos adaptadores ativos" {
    Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object {
      Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('1.1.1.1','1.0.0.1')
    }
  }
  Aplicar "QoS zerado e otimizacao de entrega off" {
    New-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched' -Force | Out-Null
    Set-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched' NonBestEffortLimit 0
    Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config' DODownloadMode 0 -ErrorAction SilentlyContinue
  }
  Aplicar "Adaptador de rede sem economia de energia e Nagle off" {
    Get-NetAdapter -Physical | ForEach-Object { Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }
    $interfaces = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
    Get-ChildItem $interfaces | ForEach-Object {
      Set-ItemProperty $_.PsPath TcpAckFrequency 1 -ErrorAction SilentlyContinue
      Set-ItemProperty $_.PsPath TCPNoDelay 1 -ErrorAction SilentlyContinue
    }
  }
}

if ($Modo -eq 'Completo') {
  Titulo "Rede: redefinir pilha"
  Aplicar "Flush DNS" { ipconfig /flushdns | Out-Null }
  Aplicar "Redefinir Winsock" { netsh winsock reset | Out-Null }
  Aplicar "Redefinir pilha IP" { netsh int ip reset | Out-Null }

  Titulo "Reparo do Windows"
  Aplicar "Verificar arquivos do sistema (sfc /scannow)" { sfc /scannow }
  Aplicar "Reparar imagem do Windows (DISM restorehealth)" { dism /online /cleanup-image /restorehealth }
  Aplicar "Limpar componentes antigos (DISM StartComponentCleanup)" { dism /online /cleanup-image /StartComponentCleanup | Out-Null }
  Aplicar "Tarefas de ociosidade (ProcessIdleTasks)" { Start-Process Rundll32.exe -ArgumentList 'advapi32.dll,ProcessIdleTasks' -Wait }
  Aplicar "Otimizar unidade C: (defrag /O)" { defrag C: /O }
}

Write-Host ""
Write-Host "Pronto. Reinicie para aplicar tudo." -ForegroundColor Red
Write-Host "Pensou em formatar? Nao formata. Chama o Azael Jr." -ForegroundColor DarkRed

if (-not $WhatIf) {
  $logPath = Join-Path ([Environment]::GetFolderPath('Desktop')) 'AzaelJr-Debloat-log.txt'
  try { $script:Log | Out-File $logPath -Encoding UTF8; Write-Host "Log salvo em: $logPath" -ForegroundColor DarkRed } catch {}
  Read-Host "Enter para sair"
}
