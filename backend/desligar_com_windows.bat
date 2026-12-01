@echo off
title Desfazer inicio automatico da API
set DEST=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\iniciar_api_gyro.bat
if exist "%DEST%" (
  del "%DEST%"
  echo A API nao vai mais ligar sozinha com o Windows.
) else (
  echo O inicio automatico nao estava ativado.
)
pause
