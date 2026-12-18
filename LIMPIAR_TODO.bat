@echo off
setlocal
title LIMPIAR TODO - Minidrama Studio Pro

echo ============================================
echo  LIMPIEZA COMPLETA Y REINICIO
echo ============================================
echo.

rem --- 1) Matar TODO (node, brave, chrome) ---
echo [1/5] Deteniendo procesos anteriores...
taskkill //FIM //IM node.exe //T >nul 2>&1
taskkill //FIM //IM brave.exe //T >nul 2>&1
taskkill //FIM //IM chrome.exe //T >nul 2>&1
timeout /t 3 /nobreak >nul

rem --- 2) Borrar caché de Brave completamente ---
echo [2/5] Limpiando caché de Brave...
set "USER_DATA=%USERPROFILE%\AppData\Local\BraveSoftware\Brave-Browser\User Data\Default"

if exist "%USER_DATA%\Cache" (
    rd /s /q "%USER_DATA%\Cache" >nul 2>&1
    echo     OK: Cache borrado
)
if exist "%USER_DATA%\Code Cache" (
    rd /s /q "%USER_DATA%\Code Cache" >nul 2>&1
    echo     OK: Code Cache borrado
)
if exist "%USER_DATA%\GPUCache" (
    rd /s /q "%USER_DATA%\GPUCache" >nul 2>&1
    echo     OK: GPU Cache borrado
)
if exist "%USER_DATA%\Service Worker" (
    rd /s /q "%USER_DATA%\Service Worker" >nul 2>&1
    echo     OK: Service Worker borrado
)

rem --- 3) Reiniciar flow-mcp ---
echo [3/5] Iniciando flow-mcp en 8787...
cd /d "C:\Users\hugot\flow-mcp"
start "" /min /d "C:\Users\hugot\flow-mcp" node dist\index.js

rem --- 4) Reiniciar proxy CORS ---
echo [4/5] Iniciando proxy CORS en 8790...
start "" /min /d "C:\Users\hugot\OneDrive\Documentos\ANTIGRAVITY\WEB_MINIDRAMAS_REFACTOR" node flow-proxy.mjs

timeout /t 4 /nobreak >nul

rem --- 5) Verificar que flow-mcp responde ---
echo [5/5] Verificando flow-mcp...
curl -s -o nul http://127.0.0.1:8787/api/health 2>nul
if errorlevel 1 (
    echo     flow-mcp no responde aún, espera un momento...
) else (
    echo     flow-mcp OK
)

echo.
echo ============================================
echo  Abriendo Brave en incógnito...
echo ============================================
start "" "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe" --incognito "http://127.0.0.1:8787/"

echo.
echo PROCESO COMPLETO.
echo Si aún ves círculos grandes, presiona Ctrl + F5 dentro de Brave.
echo.
pause
endlocal
