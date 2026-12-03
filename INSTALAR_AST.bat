@echo off
setlocal
cd /d "%~dp0ast-audit"
where node >nul 2>nul
if errorlevel 1 (
  echo No se encontro Node.js. Instale Node.js 18 o superior y vuelva a ejecutar este archivo.
  pause
  exit /b 1
)
echo Instalando TypeScript Compiler API...
npm install
if errorlevel 1 (
  echo No se pudo instalar TypeScript. Revise su conexion a Internet.
  pause
  exit /b 1
)
echo Instalacion terminada. Ya puede ejecutar la aplicacion Java.
pause
