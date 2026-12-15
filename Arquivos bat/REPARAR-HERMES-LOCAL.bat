@echo off
chcp 65001 >nul

title REPARADOR - Hermes IA 100% Local
echo ========================================================================
echo  REPARADOR E VALIDADOR - HERMES IA INDEPENDENTE (100% LOCAL)
echo ========================================================================

set LOG_FILE=%USERPROFILE%\Desktop\HERMES_REPARO_LOG.txt
echo Iniciando reparacao em %DATE% %TIME% > "%LOG_FILE%"
echo Maquina: %COMPUTERNAME% >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

set ERROS=0
set AVISOS=0
set CORRIGIDOS=0

echo [1/8] Verificando Hermes no PATH...
where hermes >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Hermes nao encontrado no PATH.
    echo Hermes nao encontrado no PATH. >> "%LOG_FILE%"
    set /a ERROS+=1
) else (
    echo [OK] Hermes encontrado no PATH.
    echo Hermes encontrado no PATH. >> "%LOG_FILE%"
)

echo [2/8] Verificando versao do Hermes...
hermes --version >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Comando 'hermes' nao responde.
    echo Comando hermes nao responde. >> "%LOG_FILE%"
    set /a ERROS+=1
) else (
    echo [OK] Hermes responde.
    echo Hermes responde. >> "%LOG_FILE%"
    hermes --version >> "%LOG_FILE%" 2>&1
)

echo [3/8] Verificando Python...
python --version >nul 2>&1
if errorlevel 1 (
    py --version >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] Python nao encontrado.
        echo Python nao encontrado. >> "%LOG_FILE%"
        set /a ERROS+=1
    ) else (
        echo [OK] Python encontrado (py).
        echo Python encontrado (py). >> "%LOG_FILE%"
    )
) else (
    echo [OK] Python encontrado.
    echo Python encontrado. >> "%LOG_FILE%"
)

echo [4/8] Verificando Ollama...
where ollama >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Ollama nao instalado ou no PATH.
    echo Ollama nao instalado. >> "%LOG_FILE%"
    set /a ERROS+=1
) else (
    echo [OK] Ollama instalado.
    echo Ollama instalado. >> "%LOG_FILE%"
)

echo [5/8] Verificando se Ollama responde...
curl -s -m 5 http://localhost:11434/api/tags >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Ollama nao responde. Tentando iniciar...
    echo Ollama nao respondia, tentando iniciar... >> "%LOG_FILE%"
    start "" ollama serve >nul 2>&1
    timeout /t 5 >nul 2>&1
    curl -s -m 5 http://localhost:11434/api/tags >nul 2>&1
    if errorlevel 1 (
        echo [ERRO] Ollama nao iniciou.
        echo Ollama nao iniciou. >> "%LOG_FILE%"
        set /a ERROS+=1
    ) else (
        echo [OK] Ollama iniciado.
        echo Ollama iniciado com sucesso. >> "%LOG_FILE%"
    )
) else (
    echo [OK] Ollama responde.
    echo Ollama responde. >> "%LOG_FILE%"
)

echo [6/8] Verificando configuracao do Hermes...
for /f "tokens=* delims=" %%a in ('hermes config get model.provider 2^>nul') do set "PROV=%%a"
for /f "tokens=* delims=" %%a in ('hermes config get model.base_url 2^>nul') do set "BASE=%%a"
for /f "tokens=* delims=" %%a in ('hermes config get model.default 2^>nul') do set "MODEL=%%a"

echo Provedor: %PROV% >> "%LOG_FILE%"
echo Base URL: %BASE% >> "%LOG_FILE%"
echo Modelo: %MODEL% >> "%LOG_FILE%"

if /I NOT "%PROV%"=="custom" (
    echo [CORRIGINDO] Definindo model.provider=custom
    hermes config set model.provider custom >nul 2>&1
    echo Definido provider=custom >> "%LOG_FILE%"
    set /a CORRIGIDOS+=1
)

if /I NOT "%BASE%"=="http://localhost:11434/v1" (
    echo [CORRIGINDO] Definindo model.base_url=http://localhost:11434/v1
    hermes config set model.base_url http://localhost:11434/v1 >nul 2>&1
    echo Definido base_url=localhost:11434/v1 >> "%LOG_FILE%"
    set /a CORRIGIDOS+=1
)

echo [7/8] Verificando modelos no Ollama...
curl -s -m 5 http://localhost:11434/api/tags > "%TEMP%\tags.json" 2>&1
if not errorlevel 1 (
    echo Modelos encontrados: >> "%LOG_FILE%"
    type "%TEMP%\tags.json" >> "%LOG_FILE%"
) else (
    echo [ERRO] Nao foi possivel consultar modelos do Ollama.
    set /a ERROS+=1
)

echo [8/8] Limpando banco de sessoes do Hermes...
del "%LOCALAPPDATA%\hermes\state.db" >nul 2>&1
del "%LOCALAPPDATA%\hermes\state.db-wal" >nul 2>&1
del "%LOCALAPPDATA%\hermes\state.db-shm" >nul 2>&1
echo Banco de sessoes limpo. >> "%LOG_FILE%"
echo [OK] Banco de sessoes limpo.

echo.
echo ========================================================================
echo  RELATORIO FINAL
echo ========================================================================
echo Erros: %ERROS%
echo Avisos: %AVISOS%
echo Corrigidos: %CORRIGIDOS%
echo.
echo Log salvo em: %LOG_FILE%
echo.
echo Teste agora: hermes chat -q "Ola, Hermes"
echo.
pause
