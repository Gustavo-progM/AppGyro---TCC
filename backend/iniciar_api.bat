@echo off
title API Gyro - NAO FECHE ESTA JANELA
cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" goto semInstalar
if not exist ".env" goto semInstalar

echo ============================================
echo  API GYRO LIGADA
echo  NAO FECHE ESTA JANELA enquanto o app estiver em uso.
echo  Para desligar: feche a janela ou aperte Ctrl+C.
echo ============================================
echo.
echo Endereco(s) deste computador na rede (use no app, porta 8000):
ipconfig | findstr /c:"IPv4"
echo.
echo Teste no navegador:  http://127.0.0.1:8000/health
echo.

".venv\Scripts\python.exe" -m uvicorn main:app --host 0.0.0.0 --port 8000

echo.
echo A API foi desligada ou ocorreu um erro (veja a mensagem acima).
pause
exit /b 0

:semInstalar
echo A instalacao ainda nao foi feita neste computador.
echo De dois cliques em  instalar.bat  primeiro.
pause
exit /b 1
