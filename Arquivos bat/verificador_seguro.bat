@echo off
chcp 65001 >nul
setlocal

rem Tenta localizar o Python no PATH
where python >nul 2>&1
if "%ERRORLEVEL%"=="0" set "PY_CMD=python"

where py >nul 2>&1
if "%ERRORLEVEL%"=="0" set "PY_CMD=py"

if not defined PY_CMD (
    echo ERRO: Python nao encontrado no PATH.
    echo Instale o Python 3 ou adicione ao PATH do sistema.
    pause
    exit /b 1
)

rem Verifica se o arquivo Python esta ao lado deste .bat
if not exist "%~dp0verificador_seguro.py" (
    echo ERRO: arquivo verificador_seguro.py nao encontrado ao lado deste .bat.
    pause
    exit /b 1
)

rem Executa o verificador passando os argumentos recebidos
"%PY_CMD%" "%~dp0verificador_seguro.py" %*

echo.
echo Pressione qualquer tecla para sair...
pause >nul
goto :eof