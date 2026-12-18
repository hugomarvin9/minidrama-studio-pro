@echo off
setlocal
title Limpiar caché de Brave - Minidrama Studio Pro

echo ============================================
echo  Limpiando caché de Brave
echo ============================================
echo.

rem Detener Brave completamente
echo [1/4] Deteniendo Brave...
taskkill //IM brave.exe //F //T >nul 2>&1
taskkill //IM chrome.exe //F //T >nul 2>&1
sleep 2

rem Definir rutas de caché de Brave
set "BRAVE_CACHE=%USERPROFILE%\AppData\Local\BraveSoftware\Brave-Browser\User Data\Default\Cache"
set "BRAVE_CODE_CACHE=%USERPROFILE%\AppData\Local\BraveSoftware\Brave-Browser\User Data\Default\Code Cache"
set "BRAVE_GPU_CACHE=%USERPROFILE%\AppData\Local\BraveSoftware\Brave-Browser\User Data\Default\GPUCache"
set "BRAVE_SERVICE_WORKER=%USERPROFILE%\AppData\Local\BraveSoftware\Brave-Browser\User Data\Default\Service Worker"

rem Borrar carpetas de caché
echo [2/4] Borrando caché de navegación...
if exist "%BRAVE_CACHE%" (
    rd /s /q "%BRAVE_CACHE%" >nul 2>&1
    echo     OK: Cache borrado
) else (
    echo     No existe: Cache
)

if exist "%BRAVE_CODE_CACHE%" (
    rd /s /q "%BRAVE_CODE_CACHE%" >nul 2>&1
    echo     OK: Code Cache borrado
) else (
    echo     No existe: Code Cache
)

if exist "%BRAVE_GPU_CACHE%" (
    rd /s /q "%BRAVE_GPU_CACHE%" >nul 2>&1
    echo     OK: GPU Cache borrado
) else (
    echo     No existe: GPU Cache
)

if exist "%BRAVE_SERVICE_WORKER%" (
    rd /s /q "%BRAVE_SERVICE_WORKER%" >nul 2>&1
    echo     OK: Service Worker borrado
) else (
    echo     No existe: Service Worker
)

rem Abrir Brave en incógnito con la app
echo [3/4] Abriendo Brave en incógnito...
start "" "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe" --incognito "http://127.0.0.1:8787/"

echo.
echo [4/4] Listo. Brave se abrió en incógnito con la caché limpiada.
echo.
echo Si aún ves la versión antigua, presiona Ctrl + F5 dentro de Brave.
echo.
pause
endlocal
