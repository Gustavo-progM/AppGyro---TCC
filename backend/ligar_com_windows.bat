@echo off
title Ligar a API junto com o Windows
set DEST=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iniciar_api_gyro.bat

> "%DEST%" echo @echo off
>> "%DEST%" echo start "API Gyro" /min "%~dp0iniciar_api.bat"

if exist "%DEST%" (
  echo Pronto! A API vai ligar sozinha sempre que voce entrar no Windows.
  echo Ela abre minimizada na barra de tarefas. Nao feche essa janela.
) else (
  echo Nao foi possivel configurar. Tente de novo.
)
echo.
echo Para desfazer, use desligar_com_windows.bat
pause
