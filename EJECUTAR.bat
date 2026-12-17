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

rem --- 2) Proxy CORS (8790) --------------------
set PROXY_UP=0
netstat -ano | findstr ":8790" | findstr "LISTENING" >nul
if not errorlevel 1 set PROXY_UP=1
if "%PROXY_UP%"=="1" (
  echo [ok] proxy CORS ya corria en 8790
) else (
  start "flow-proxy" /min /d "%~dp0." node flow-proxy.mjs
  echo [ok] proxy CORS lanzado en 8790
)

rem --- 3) Instancia flow-mcp principal (8787) --
set FLOWMCP=%USERPROFILE%\flow-mcp
if exist "%FLOWMCP%\dist\index.js" (
  set MCP_UP=0
  netstat -ano | findstr ":8787" | findstr "LISTENING" >nul
  if not errorlevel 1 set MCP_UP=1
  if "%MCP_UP%"=="1" (
    echo [ok] flow-mcp ya corria en 8787
  ) else (
    start "flow-mcp-8787" /min /d "%FLOWMCP%" node dist\index.js
    echo [ok] instancia flow-mcp lanzada en 8787
  )
) else (
  echo [AVISO] No encuentro %FLOWMCP%\dist\index.js
  echo         Instala flow-mcp asi:
  echo         git clone https://github.com/GTAI-1/flow-mcp "%FLOWMCP%"
  echo         cd "%FLOWMCP%" ^&^& npm install ^&^& npm run build ^&^& npm run login
)

rem --- 4) Esperar al servicio y abrir ----------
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
start "" "http://127.0.0.1:8787/"
echo.
echo Stack listo: http://127.0.0.1:8787/
echo (cierra esta ventana cuando quieras; los servidores quedan en sus ventanas minimizadas)
ping -n 5 127.0.0.1 >nul
endlocal