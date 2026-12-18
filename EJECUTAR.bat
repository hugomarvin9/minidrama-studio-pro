@echo off
setlocal
title Minidrama Studio Pro - lanzador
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

rem --- 2) Chrome con perfil dedicado y depuracion -------------
set CHROME=
if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
  set CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"
) else if exist "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" (
  set CHROME="C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
)
set CHROME_PROFILE=%USERPROFILE%\flow-profile
if defined CHROME (
  set CHROME_UP=0
  netstat -ano | findstr ":9222" | findstr "LISTENING" >nul
  if not errorlevel 1 set CHROME_UP=1
  if "%CHROME_UP%"=="1" (
    echo [ok] Chrome con depuracion ya corria en 9222
  ) else (
    start "" /min %CHROME% --remote-debugging-port=9222 --user-data-dir="%CHROME_PROFILE%"
    echo [ok] Chrome con depuracion lanzado en 9222
  )
) else (
  echo [AVISO] No encuentro Chrome. Se usara el navegador predeterminado.
)

rem --- 3) Proxy CORS (8790) --------------------
set PROXY_UP=0
netstat -ano | findstr ":8790" | findstr "LISTENING" >nul
if not errorlevel 1 set PROXY_UP=1
if "%PROXY_UP%"=="1" (
  echo [ok] proxy CORS ya corria en 8790
) else (
  echo [ok] proxy CORS lanzado en 8790 (segundo plano)
  powershell -WindowStyle Hidden -Command "node flow-proxy.mjs"
)

rem --- 4) flow-mcp (8787) --------------------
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
    echo [ok] flow-mcp lanzado en 8787 (segundo plano)
    start "" /min /d "%FLOWMCP%" powershell -WindowStyle Hidden -Command "node dist/index.js"
  )
) else (
  echo [AVISO] No encuentro flow-mcp en %FLOWMCP%
  echo         Instala flow-mcp asi:
  echo         git clone https://github.com/GTAI-1/flow-mcp "%FLOWMCP%"
  echo         cd "%FLOWMCP%" ^&^& npm install ^&^& npm run build ^&^& npm run login
)

rem --- 5) Servidor web en puerto 9999 ------------
set WEB_UP=0
netstat -ano | findstr ":9999" | findstr "LISTENING" >nul
if not errorlevel 1 set WEB_UP=1
if "%WEB_UP%"=="1" (
  echo [ok] servidor web ya corria en 9999
) else (
  echo [ok] servidor web lanzado en 9999 (segundo plano)
  start "" /min /d "%~dp0." powershell -WindowStyle Hidden -Command "python servidor_simple.py"
)

rem --- 6) Esperar a flow-mcp ---------------------
echo Esperando a flow-mcp en http://127.0.0.1:8787/ ...
set /a INTENTOS=0
:esperar
ping -n 3 127.0.0.1 >nul
curl -s -o nul http://127.0.0.1:8787/api/health 2>nul
if not errorlevel 1 goto listo
set /a INTENTOS+=1
if %INTENTOS% lss 30 goto esperar
echo [AVISO] flow-mcp no responde aun; mira las ventanas minimizadas.
goto abrir

:listo
echo [ok] flow-mcp responde.

:abrir
echo Abriendo en Chrome: http://127.0.0.1:9999/ (puerto limpio, sin cache de Brave)
if defined CHROME (
  start "" %CHROME% "http://127.0.0.1:9999/"
) else (
  start "" "http://127.0.0.1:9999/"
)
echo.
echo Stack listo:
echo   flow-mcp:     http://127.0.0.1:8787/
echo   proxy CORS:    http://127.0.0.1:8790/
echo   App (web):     http://127.0.0.1:9999/
echo.
echo Los servidores corren en segundo plano sin ventana visible.
echo Cuando termines, ejecuta DETENER_TODO.bat para cerrar todo.
ping -n 5 127.0.0.1 >nul
endlocal
