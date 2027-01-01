@echo off
color 0C
title Azael Jr - Debloat Windows 11

echo                   /\
echo                  /  \
echo                 / /\ \
echo                / /  \ \
echo               / / /\ \ \
echo              /_/ /  \ \_\
echo                 / /\ \
echo                / /  \ \
echo               ^| ^| () ^| ^|
echo               ^| ^|    ^| ^|
echo              /  ^|    ^|  \
echo             /   ^|    ^|   \
echo            ^|  __^|    ^|__  ^|
echo            ^| ^|  ^|    ^|  ^| ^|
echo             \ \ ^|    ^| / /
echo              \ \^|    ^|/ /
echo               ^| ^|    ^| ^|
echo               ^| ^|    ^| ^|
echo              /^| ^|    ^| ^|\
echo             / ^| ^|    ^| ^| \
echo            *  ^| ^|    ^| ^|  *
echo               ^|_^|    ^|_^|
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
echo Escolha o modo:
echo   1) Conservador - limpeza, privacidade e visual leve
echo   2) Jogos       - conservador + desempenho pra jogos
echo   3) Completo    - jogos + rede completa e reparo
set /p MODO="Digite 1, 2 ou 3 (Enter = 2): "
if "%MODO%"=="" set MODO=2
echo Modo escolhido: %MODO% > "%USERPROFILE%\Desktop\AzaelJr-Debloat-log.txt"

echo.
echo == Ponto de restauracao ==
powershell -NoProfile -Command "Enable-ComputerRestore -Drive $env:SystemDrive -ErrorAction SilentlyContinue; try { Checkpoint-Computer -Description 'Antes AzaelJr Debloat' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop; '[ok] Ponto de restauracao criado' } catch { '[falhou] Ponto de restauracao NAO criado - seguindo mesmo assim' }"

echo.
echo == Energia: desempenho maximo ==
powershell -NoProfile -Command "$s=powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61; if($s -match '[0-9a-fA-F-]{36}'){ powercfg /setactive $Matches[0] }"
powercfg /change standby-timeout-ac 0
powercfg /change monitor-timeout-ac 15
powercfg -h off
powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setactive SCHEME_CURRENT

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
powershell -NoProfile -Command "$apps='Microsoft.BingNews','Microsoft.BingWeather','Microsoft.GetHelp','Microsoft.Getstarted','Microsoft.MicrosoftOfficeHub','Microsoft.MicrosoftSolitaireCollection','Microsoft.People','Microsoft.Todos','Microsoft.WindowsFeedbackHub','Microsoft.WindowsMaps','Microsoft.YourPhone','Microsoft.ZuneMusic','Microsoft.ZuneVideo','Clipchamp.Clipchamp','MicrosoftTeams','MSTeams','SpotifyAB.SpotifyMusic'; foreach($a in $apps){ Get-AppxPackage -Name $a | Remove-AppxPackage -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq $a | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null }"

echo.
echo == Limpeza ==
del /q /f /s "%TEMP%\*" >nul 2>&1
del /q /f /s "C:\Windows\Temp\*" >nul 2>&1
powershell -NoProfile -Command "Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches' | ForEach-Object { Set-ItemProperty $_.PsPath StateFlags0001 2 -ErrorAction SilentlyContinue }"
cleanmgr /sagerun:1

echo.
echo == Servicos seguros ==
sc config DiagTrack start= disabled >nul 2>&1
sc config dmwappushservice start= disabled >nul 2>&1
sc config MapsBroker start= disabled >nul 2>&1
sc config RetailDemo start= disabled >nul 2>&1
if not "%MODO%"=="1" (
  sc config SysMain start= disabled >nul 2>&1
  sc config WSearch start= disabled >nul 2>&1
)

if "%MODO%"=="1" goto fim

echo.
echo == Jogos: desempenho e latencia ==
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\GameBar" /v AllowAutoGameMode /t REG_DWORD /d 1 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d 0 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d 0 /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d 0 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehaviorMode /t REG_DWORD /d 2 /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_HonorUserFSEBehaviorMode /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "GPU Priority" /t REG_DWORD /d 8 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v Priority /t REG_DWORD /d 6 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d High /f >nul

echo.
echo == Rede: DNS Cloudflare, QoS, latencia ==
powershell -NoProfile -Command "Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | ForEach-Object { Set-DnsClientServerAddress -InterfaceIndex $_.ifIndex -ServerAddresses ('1.1.1.1','1.0.0.1') }"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched" /v NonBestEffortLimit /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config" /v DODownloadMode /t REG_DWORD /d 0 /f >nul
powershell -NoProfile -Command "Get-NetAdapter -Physical | ForEach-Object { Disable-NetAdapterPowerManagement -Name $_.Name -ErrorAction SilentlyContinue }; Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object { Set-ItemProperty $_.PsPath TcpAckFrequency 1 -ErrorAction SilentlyContinue; Set-ItemProperty $_.PsPath TCPNoDelay 1 -ErrorAction SilentlyContinue }"

if not "%MODO%"=="3" goto fim

echo.
echo == Rede: redefinir pilha ==
ipconfig /flushdns
netsh winsock reset
netsh int ip reset

echo.
echo == Reparo do Windows ==
sfc /scannow
dism /online /cleanup-image /restorehealth
dism /online /cleanup-image /StartComponentCleanup
start /wait Rundll32.exe advapi32.dll,ProcessIdleTasks
defrag C: /O

:fim
echo.
echo Pronto. Reinicie para aplicar tudo.
echo Pensou em formatar? Nao formata. Chama o Azael Jr.
pause
