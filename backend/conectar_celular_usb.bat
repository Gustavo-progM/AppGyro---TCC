@echo off
title Conectar o celular ao computador pelo cabo USB
echo ============================================
echo  CONECTAR O CELULAR A API PELO CABO USB
echo  (nao precisa de Wi-Fi nem da mesma rede)
echo ============================================
echo.

set ADB=adb
where adb >nul 2>nul
if not errorlevel 1 goto achou

set ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe
if exist "%ADB%" goto achou

echo O programa "adb" nao foi encontrado neste computador.
echo Ele vem junto do Android Studio, na pasta Sdk\platform-tools.
pause
exit /b 1

:achou
echo Celulares conectados (o seu deve aparecer como "device"):
"%ADB%" devices
echo.

"%ADB%" reverse tcp:8000 tcp:8000
if errorlevel 1 goto erro

echo.
echo Pronto! O celular agora acessa a API deste computador pelo cabo.
echo No app, o endereco deve ser:  http://127.0.0.1:8000
echo.
echo Mantenha o cabo conectado e a API ligada (iniciar_api.bat).
echo Se o cabo for desconectado, rode este arquivo de novo.
pause
exit /b 0

:erro
echo.
echo Nao foi possivel conectar. Confira:
echo  - o cabo USB esta ligado e o celular em "Transferencia de arquivos"
echo  - a Depuracao USB esta ativada nas Opcoes do desenvolvedor
echo  - se apareceu uma pergunta no celular, toque em Permitir
pause
exit /b 1
