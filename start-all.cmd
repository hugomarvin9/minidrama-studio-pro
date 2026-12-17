@echo off
rem Levanta el stack del Minidrama Studio: flow-mcp (instancia por cuenta) + proxy CORS.
rem Depois: abre http://127.0.0.1:8787/  (la app se sirve sola con el token inyectado)
cd /d %~dp0
start "flow-proxy" cmd /c "node flow-proxy.mjs"
if exist "%USERPROFILE%\flow-mcp\dist\index.js" (
  start "flow-mcp-8787" cmd /c "cd /d %USERPROFILE%\flow-mcp && node dist/index.js"
) else (
  echo No encuentro %USERPROFILE%\flow-mcp\dist\index.js — instala flow-mcp primero.
)
echo Stack lanzado. Abre http://127.0.0.1:8787/