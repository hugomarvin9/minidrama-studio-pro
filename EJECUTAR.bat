@echo off
setlocal
title Minidrama Studio Pro - lanzador de stack
cd /d "%~dp0"

echo ============================================
echo  Minidrama Studio Pro - lanzador de stack
echo ============================================
echo.

rem --- 1) Node.js en el PATH -------------------
where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js no esta en el PATH. Instalalo desde https://nodejs.org
  pause
  exit /b 1
)

rem --- 2) Chrome con perfil dedicado y depuracion (puerto 9222) -------------
set CHROME=C:\Program Files\Google\Chrome\Application\chrome.exe
set CHROME_PROFILE=%USERPROFILE%\flow-profile
if exist "%CHROME%" (
  set CHROME_UP=0
  netstat -ano | findstr ":9222" | findstr "LISTENING" >nul
  if not errorlevel 1 set CHROME_UP=1
  if "%CHROME_UP%"=="1" (
    echo [ok] Chrome con depuracion ya corria en 9222
  ) else (
    start "" /min "%CHROME%" --remote-debugging-port=9222 --user-data-dir="%CHROME_PROFILE%"
    echo [ok] Chrome con depuracion lanzado en 9222 (perfil: %CHROME_PROFILE%)
    echo [IMPORTANTE] Inicia sesion en Google y abre https://flow.google.com en esa ventana.
  )
) else (
  echo [AVISO] No encuentro Chrome en %CHROME%
)

rem --- 3) Proxy CORS (8790) --------------------
set PROXY_UP=0
netstat -ano | findstr ":8790" | findstr "LISTENING" >nul
if not errorlevel 1 set PROXY_UP=1
if "%PROXY_UP%"=="1" (
  echo [ok] proxy CORS ya corria en 8790
) else (
  start "" /min /d "%~dp0." node flow-proxy.mjs
  echo [ok] proxy CORS lanzado en 8790
)

rem --- 4) Instancia flow-mcp principal (8787) con perfil dedicado --
set FLOWMCP=%USERPROFILE%\flow-mcp
set FLOW_MCP_HOME=%USERPROFILE%\flow-mcp-home
set FLOW_MCP_PORT=8787
if exist "%FLOWMCP%\dist\index.js" (
  set MCP_UP=0
  netstat -ano | findstr ":8787" | findstr "LISTENING" >nul
  if not errorlevel 1 set MCP_UP=1
  if "%MCP_UP%"=="1" (
    echo [ok] flow-mcp ya corria en 8787
  ) else (
    start "" /min /d "%FLOWMCP%" node dist\index.js
    echo [ok] instancia flow-mcp lanzada en 8787 (home: %FLOW_MCP_HOME%)
  )
) else (
  echo [AVISO] No encuentro %FLOWMCP%\dist\index.js
  echo         Instala flow-mcp asi:
  echo         git clone https://github.com/GTAI-1/flow-mcp "%FLOWMCP%"
  echo         cd "%FLOWMCP%" ^&^& npm install ^&^& npm run build ^&^& npm run login
)

rem --- 5) Servidor simple en puerto 9999 (sin cache de Brave) -------------
set WEB_UP=0
netstat -ano | findstr ":9999" | findstr "LISTENING" >nul
if not errorlevel 1 set WEB_UP=1
if "%WEB_UP%"=="1" (
  echo [ok] servidor web ya corria en 9999
) else (
  start "" /min /d "%~dp0." python servidor_simple.py
  echo [ok] servidor web lanzado en 9999
)

rem --- 6) Esperar a flow-mcp --------------------------------------
echo Esperando a flow-mcp en http://127.0.0.1:8787/ ...
set /a INTENTOS=0
:esperar
ping -n 3 127.0.0.1 >nul
curl -s -o nul http://127.0.0.1:8787/api/health 2>nul
if not errorlevel 1 goto listo
set /a INTENTOS+=1
if %INTENTOS% lss 30 goto esperar
echo [AVISO] flow-mcp no responde aun; mira la ventana minimizada del servidor.
goto abrir

:listo
echo [ok] flow-mcp responde.

:abrir
echo Abriendo app en http://127.0.0.1:9999/ (puerto limpio, sin cache de Brave)
start "" "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe" "http://127.0.0.1:9999/"
echo.
echo Stack listo:
echo   flow-mcp:     http://127.0.0.1:8787/
echo   proxy CORS:    http://127.0.0.1:8790/
echo   App (web):     http://127.0.0.1:9999/
echo.
echo (cierra esta ventana cuando quieras; los servidores quedan en sus ventanas minimizadas)
ping -n 5 127.0.0.1 >nul
endlocal
