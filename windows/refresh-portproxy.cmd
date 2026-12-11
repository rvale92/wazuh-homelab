@echo off
setlocal EnableExtensions EnableDelayedExpansion
rem Review copy only. No task in the live environment points to this file.
rem Usage: refresh-portproxy.cmd TAILSCALE_IPV4 --apply
rem Omit --apply for a no-change preview (does not start WSL).
set "LISTEN_IP=%~1"
set "MODE=%~2"
if not defined LISTEN_IP goto usage
rem Restrict input to numeric Tailscale IPv4 before using it in a command.
echo(!LISTEN_IP!|%SystemRoot%\System32\findstr.exe /r /x "100\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul
if errorlevel 1 goto usage
for /f "tokens=1-4 delims=." %%a in ("!LISTEN_IP!") do (
  if %%b LSS 64 goto usage
  if %%b GTR 127 goto usage
  if %%c GTR 255 goto usage
  if %%d GTR 255 goto usage
)
if not defined MODE (
  echo PREVIEW ONLY: resolve Ubuntu-22.04 IP and refresh Wazuh TCP ports on !LISTEN_IP!.
  echo Ports: 443 1514 1515 55000 9200. Monitoring 9090/3000 untouched.
  exit /b 0
)
if not "!MODE!"=="--apply" goto usage
set "WSLIP="
for /L %%i in (1,1,30) do (
  for /f "tokens=1" %%a in ('wsl.exe -d Ubuntu-22.04 -e hostname -I 2^>nul') do (
    set "WSLIP=%%a"
    goto gotip
  )
  timeout /t 2 /nobreak >nul
)
:gotip
if not defined WSLIP (
  echo ERROR: could not resolve WSL2 IP.
  exit /b 1
)
rem Refuse malformed or non-IPv4 discovery results before modifying proxies.
echo(!WSLIP!|%SystemRoot%\System32\findstr.exe /r /x "[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul
if errorlevel 1 (
  echo ERROR: WSL discovery did not return an IPv4 address. No proxy changed.
  exit /b 1
)
rem Verify the chosen listener address is present before removing any proxy.
netsh interface ipv4 show addresses | %SystemRoot%\System32\findstr.exe /e /l /c:"!LISTEN_IP!" >nul
if errorlevel 1 (
  echo ERROR: listener address is not available. No proxy changed.
  exit /b 1
)
for %%p in (443 1514 1515 55000 9200) do (
  rem Removing an absent entry is harmless; every add must succeed.
  netsh interface portproxy delete v4tov4 listenaddress=0.0.0.0 listenport=%%p >nul 2>&1
  netsh interface portproxy delete v4tov4 listenaddress=!LISTEN_IP! listenport=%%p >nul 2>&1
  netsh interface portproxy add v4tov4 listenaddress=!LISTEN_IP! listenport=%%p connectaddress=!WSLIP! connectport=%%p
  if errorlevel 1 (
    echo ERROR: failed to update TCP port %%p. Review partial forwarding state.
    exit /b 1
  )
)
echo Wazuh TCP portproxy refreshed successfully. Monitoring ports unchanged.
exit /b 0
:usage
echo Usage: refresh-portproxy.cmd TAILSCALE_IPV4 [--apply]
echo Supply the actual assigned 100.64.0.0/10 IPv4 address, without leading zeroes.
exit /b 2
