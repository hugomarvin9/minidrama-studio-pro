@echo off
setlocal
title Detener Minidrama Studio Pro

echo ============================================
echo  Deteniendo Minidrama Studio Pro
echo ============================================
echo.

echo Deteniendo servidores...
taskkill //FIM //IM node.exe >nul 2>&1
taskkill //FIM //IM python.exe >nul 2>&1

echo.
echo Servidores detenidos:
echo   - flow-mcp (8787)
echo   - proxy CORS (8790)
echo   - servidor web (9999)
echo.
echo Las ventanas de consola se cerraron automaticamente.
echo.
echo Para volver a iniciar, ejecuta EJECUTAR.bat
pause
endlocal
