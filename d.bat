@echo off
color 0C
title Azael Jr - Debloat Windows 11
echo ==================================================
echo   AZAEL JR - DEBLOAT WINDOWS 11 (CMD)
echo   Pensou em formatar? Nao formata. Chama o Azael Jr.
echo ==================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Execute como Administrador.
  pause
  exit /b 1
)

echo.
echo == Ponto de restauracao ==
powershell -NoProfile -Command "Enable-ComputerRestore -Drive $env:SystemDrive -ErrorAction SilentlyContinue; Checkpoint-Computer -Description 'Antes AzaelJr Debloat' -RestorePointType MODIFY_SETTINGS -ErrorAction SilentlyContinue"

echo.
echo == Energia: desempenho maximo ==
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 15
powercfg -h off

echo.
echo == Visual leve, tema escuro, destaque vermelho ==
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v SystemUsesLightTheme /t REG_DWORD /d 0 /f >nul

echo.
echo == Privacidade, anuncios e sugestoes ==
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338393Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353694Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353696Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SilentInstalledAppsEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 1 /f >nul

echo.
echo == Barra de tarefas e segundo plano ==
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul

echo.
echo == Remover bloatware ==
powershell -NoProfile -Command "Get-AppxPackage -Name Microsoft.BingNews,Microsoft.BingWeather,Microsoft.GetHelp,Microsoft.Getstarted,Microsoft.MicrosoftOfficeHub,Microsoft.MicrosoftSolitaireCollection,Microsoft.People,Microsoft.Todos,Microsoft.WindowsFeedbackHub,Microsoft.WindowsMaps,Microsoft.YourPhone,Microsoft.ZuneMusic,Microsoft.ZuneVideo,Clipchamp.Clipchamp,MicrosoftTeams,MSTeams,SpotifyAB.SpotifyMusic | Remove-AppxPackage -ErrorAction SilentlyContinue"

echo.
echo == Limpeza ==
del /q /f /s "%TEMP%\*" >nul 2>&1
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1
cleanmgr /sagerun:1

echo.
echo == Servicos seguros ==
sc config DiagTrack start= disabled >nul 2>&1
sc config dmwappushservice start= disabled >nul 2>&1
sc config MapsBroker start= disabled >nul 2>&1
sc config RetailDemo start= disabled >nul 2>&1

echo.
echo == Rede: DNS Cloudflare, QoS, otimizacao de entrega ==
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('1.1.1.1','1.0.0.1') }"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v NonBestEffortLimit /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config" /v DODownloadMode /t REG_DWORD /d 0 /f >nul
powershell -NoProfile -Command "Get-NetAdapter -Physical | ForEach-Object { Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }"

echo.
echo == Rede: redefinir pilha ==
ipconfig /flushdns
ipconfig /release
ipconfig /renew
netsh winsock reset
netsh int ip reset
netsh interface tcp show global

echo.
echo == Desempenho e reparo ==
bcdedit /set useplatformclock true
sfc /scannow
start /wait Rundll32.exe advapi32.dll,ProcessIdleTasks
dism /online /cleanup-image /restorehealth
defrag C: /O

echo.
echo Pronto. Reinicie para aplicar tudo.
echo Pensou em formatar? Nao formata. Chama o Azael Jr.
pause
