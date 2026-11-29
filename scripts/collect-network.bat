@echo off
REM First-line network capture: ipconfig, ping and nslookup.
REM Usage: collect-network.bat [target]
setlocal
set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=1.1.1.1"

echo ===== ipconfig /all =====
ipconfig /all
echo.
echo ===== ping %TARGET% =====
ping -n 4 "%TARGET%"
echo.
echo ===== nslookup %TARGET% =====
nslookup "%TARGET%"
endlocal
