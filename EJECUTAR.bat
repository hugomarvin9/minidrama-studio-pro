@echo off
setlocal
title Minidrama Studio Pro - Lanzador Definitivo
cd /d "%~dp0"

echo ============================================
echo  Minidrama Studio Pro - Lanzador Definitivo
echo ============================================
echo.

rem --- 1) Verificar Node.js -------------------
where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js no esta en el PATH.
  echo   Instalo desde https://nodejs.org
  pause
  exit /b 1
)
echo [ok] Node.js encontrado

rem --- 2) Abrir Chrome con perfil dedicado -------------
set CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"
if not exist %CHROME% (
  set CHROME="C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
)
if exist %CHROME% (
  set CHROME_UP=0
  netstat -ano | findstr ":9222" | findstr "LISTENING" >nul
  if not errorlevel 1 set CHROME_UP=1
  if "%CHROME_UP%"=="1" (
    echo [ok] Chrome ya corria en puerto 9222
  ) else (
    echo Iniciando Chrome con perfil dedicado...
    start "" /min %CHROME% --remote-debugging-port=9222 --user-data-dir="%USERPROFILE%\flow-profile"
    timeout /t 3 /nobreak >nul
    echo [ok] Chrome lanzado
  )
) else (
  echo [AVISO] No se encontro Chrome. Se usara el navegador predeterminado.
)

rem --- 3) Instalar dependencias de flow-mcp si faltan -------------
set FLOWMCP=%USERPROFILE%\flow-mcp
if exist "%FLOWMCP%\dist\index.js" (
  echo [ok] flow-mcp ya esta instalado
) else (
  echo [AVISO] flow-mcp no esta instalado. Instalando...
  if not exist "%FLOWMCP%" (
    git clone https://github.com/GTAI-1/flow-mcp "%FLOWMCP%"
  )
  cd /d "%FLOWMCP%"
  npm install
  npm run build
  cd /d "%~dp0"
  echo [ok] flow-mcp instalado
)

rem --- 4) Lanzar flow-mcp (8787) --------------------
set FLOW_MCP_HOME=%USERPROFILE%\flow-mcp-home
set FLOW_MCP_PORT=8787
set MCP_UP=0
netstat -ano | findstr ":8787" | findstr "LISTENING" >nul
if not errorlevel 1 set MCP_UP=1
if "%MCP_UP%"=="1" (
  echo [ok] flow-mcp ya corria en 8787
) else (
  echo Iniciando flow-mcp en 8787...
  start "" /min /d "%FLOWMCP%" powershell -WindowStyle Hidden -Command "node dist/index.js"
  echo [ok] flow-mcp lanzado
)

rem --- 5) Lanzar proxy CORS (8790) --------------------
set PROXY_UP=0
netstat -ano | findstr ":8790" | findstr "LISTENING" >nul
if not errorlevel 1 set PROXY_UP=1
if "%PROXY_UP%"=="1" (
  echo [ok] proxy CORS ya corria en 8790
) else (
  echo Iniciando proxy CORS en 8790...
  start "" /min /d "%~dp0." powershell -WindowStyle Hidden -Command "node flow-proxy.mjs"
  echo [ok] proxy CORS lanzado
)

rem --- 6) Lanzar servidor web (9999) --------------------
set WEB_UP=0
netstat -ano | findstr ":9999" | findstr "LISTENING" >nul
if not errorlevel 1 set WEB_UP=1
if "%WEB_UP%"=="1" (
  echo [ok] servidor web ya corria en 9999
) else (
  echo Iniciando servidor web en 9999...
  start "" /min /d "%~dp0." powershell -WindowStyle Hidden -Command "python servidor_simple.py"
  echo [ok] servidor web lanzado
)

rem --- 7) Esperar a flow-mcp ---------------------
echo Esperando a flow-mcp en http://127.0.0.1:8787/ ...
set /a INTENTOS=0
:esperar
ping -n 2 127.0.0.1 >nul
curl -s -o nul http://127.0.0.1:8787/api/health 2>nul
if not errorlevel 1 goto listo
set /a INTENTOS+=1
if %INTENTOS% lss 30 goto esperar
echo [AVISO] flow-mcp no responde despues de 30 intentos.
echo   Revisa la ventana minimizada de flow-mcp.
goto abrir

:listo
echo [ok] flow-mcp responde en 8787.

:abrir
echo Abriendo en Chrome: http://127.0.0.1:9999/
start "" %CHROME% "http://127.0.0.1:9999/"
echo.
echo ============================================
echo  Stack listo!
echo   flow-mcp:     http://127.0.0.1:8787/
echo   proxy CORS:    http://127.0.0.1:8790/
echo   App (web):     http://127.0.0.1:9999/
echo ============================================
echo.
echo Si no se abre Chrome, abre manualmente:
echo   http://127.0.0.1:9999/
echo.
ping -n 3 127.0.0.1 >nul
endlocal
