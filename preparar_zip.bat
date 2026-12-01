@echo off
title Preparar o projeto para compartilhar (ZIP limpo)
cd /d "%~dp0"

if not exist "pubspec.yaml" goto foraDaPasta
where tar >nul 2>nul
if errorlevel 1 goto erro

set BASE=%TEMP%\gyro_zip
set PASTA=%BASE%\appgyroteste
set ZIP=%~dp0appgyroteste.zip

echo [1/3] Copiando o projeto sem os arquivos pesados e sem as senhas...
if exist "%BASE%" rmdir /s /q "%BASE%"

robocopy "%~dp0." "%PASTA%" /E /XD build .dart_tool .gradle .idea .git .venv __pycache__ uploads node_modules Pods /XF .env local.properties .flutter-plugins .flutter-plugins-dependencies *.iml *.zip /NFL /NDL /NJH /NJS /NP

echo.
echo [2/3] Aguardando o Windows liberar os arquivos...
timeout /t 5 /nobreak >nul

echo [3/3] Compactando...
if exist "%ZIP%" del "%ZIP%"
tar -a -c -f "%ZIP%" -C "%BASE%" appgyroteste
if not errorlevel 1 goto ok

echo Nao deu certo. Tentando de novo...
timeout /t 8 /nobreak >nul
if exist "%ZIP%" del "%ZIP%"
tar -a -c -f "%ZIP%" -C "%BASE%" appgyroteste
if errorlevel 1 goto erro

:ok
rmdir /s /q "%BASE%"
echo.
echo ============================================
echo  PRONTO!  Arquivo criado nesta pasta:
echo  appgyroteste.zip
echo  Envie esse arquivo (ele NAO leva a senha do banco).
echo ============================================
pause
exit /b 0

:foraDaPasta
echo Este arquivo precisa ficar DENTRO da pasta do projeto,
echo no mesmo lugar do arquivo pubspec.yaml.
pause
exit /b 1

:erro
echo.
echo Nao foi possivel criar o ZIP automaticamente.
echo A copia limpa do projeto esta em:
echo   %PASTA%
echo Faca assim: abra essa pasta, clique com o botao direito em
echo "appgyroteste" e escolha  Enviar para ^> Pasta compactada.
pause
exit /b 1
