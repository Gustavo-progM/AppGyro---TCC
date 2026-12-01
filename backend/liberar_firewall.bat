@echo off
title Liberar a porta da API no Windows
net session >nul 2>&1
if errorlevel 1 goto semAdmin

netsh advfirewall firewall delete rule name="API Gyro 8000" >nul 2>&1
netsh advfirewall firewall add rule name="API Gyro 8000" dir=in action=allow protocol=TCP localport=8000 profile=private
if errorlevel 1 goto erro

echo.
echo Pronto! Os celulares na mesma rede Wi-Fi (rede privada) ja podem acessar a API.
pause
exit /b 0

:semAdmin
echo Este arquivo precisa ser aberto como ADMINISTRADOR.
echo Clique com o botao direito no arquivo e escolha "Executar como administrador".
pause
exit /b 1

:erro
echo Nao foi possivel liberar a porta.
pause
exit /b 1
