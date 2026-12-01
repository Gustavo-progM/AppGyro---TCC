@echo off
title Instalacao da API Gyro
cd /d "%~dp0"

echo ============================================
echo  INSTALACAO DA API GYRO (so precisa fazer uma vez)
echo ============================================
echo.

set PY=py
where py >nul 2>nul
if errorlevel 1 set PY=python
where %PY% >nul 2>nul
if errorlevel 1 goto sempython

if exist ".venv\Scripts\python.exe" goto pacotes
echo [1/3] Criando o ambiente do Python...
%PY% -m venv .venv
if errorlevel 1 goto erro

:pacotes
echo [2/3] Instalando os pacotes (pode demorar alguns minutos)...
".venv\Scripts\python.exe" -m pip install --upgrade pip
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 goto erro

echo.
echo [3/3] Configurando a conexao com o banco de dados...
".venv\Scripts\python.exe" configurar.py
if errorlevel 1 goto erro

echo.
echo ============================================
echo  Instalacao concluida!
echo  Para ligar a API, de dois cliques em:  iniciar_api.bat
echo ============================================
pause
exit /b 0

:sempython
echo O Python nao foi encontrado neste computador.
echo Instale o Python 3.11 ou mais novo em https://www.python.org/downloads/
echo IMPORTANTE: marque a opcao "Add python.exe to PATH" na instalacao.
echo Depois rode este arquivo de novo.
pause
exit /b 1

:erro
echo.
echo Ocorreu um erro. Copie a mensagem acima e envie para quem cuida do sistema.
pause
exit /b 1
