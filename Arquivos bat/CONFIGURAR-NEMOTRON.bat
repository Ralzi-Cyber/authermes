@echo off
chcp 65001 >nul
cls

echo ========================================================================
echo  CONFIGURAR HERMES - DE CLAUDE-OPUS PARA NEMOTRON
echo ========================================================================
echo.
echo  Este script reconfigura o Hermes (ja instalado) para usar
echo  o Nemotron-3.5 da NVIDIA em vez do Claude-Opus.
echo.

REM ========================================================================
REM 1. Verificar Hermes
REM ========================================================================
echo [1/4] Verificando Hermes Agent...
where hermes >nul 2>&1
if errorlevel 1 (
    echo    ERRO: Hermes nao encontrado no PATH.
    echo    Instale o Hermes primeiro ou adicione ao PATH:
    echo    %LOCALAPPDATA%\hermes\hermes-agent\.hermes\bin
) else (
    echo    [OK] Hermes encontrado.
    hermes --version >nul 2>&1
    if errorlevel 1 (
        echo    AVISO: Comando hermes nao responde corretamente.
    ) else (
        echo    Versao:
        hermes --version
    )
)

echo.

REM ========================================================================
REM 2. API KEY
REM ========================================================================
echo [2/4] Informe sua API KEY da NVIDIA...
set API_KEY=
set /p API_KEY="Digite a chave: "
if "%API_KEY%"=="" (
    echo    ERRO: Chave nao informada.
) else (
    echo    [OK] Chave recebida.
)

echo.

REM ========================================================================
REM 3. Configurar Hermes
REM ========================================================================
echo [3/4] Alterando configuracao de Claude-Opus para Nemotron...

echo    Definindo model.provider = custom...
hermes config set model.provider custom >nul 2>&1
if errorlevel 1 (
    echo    ERRO: Falha ao definir model.provider.
) else (
    echo    [OK] model.provider = custom
)

echo    Definindo model.base_url = https://integrate.api.nvidia.com/v1...
hermes config set model.base_url https://integrate.api.nvidia.com/v1 >nul 2>&1
if errorlevel 1 (
    echo    ERRO: Falha ao definir model.base_url.
) else (
    echo    [OK] model.base_url = https://integrate.api.nvidia.com/v1
)

echo    Definindo model.default = nemotron-3.5-super-vl-120b-a12b...
hermes config set model.default nemotron-3.5-super-vl-120b-a12b >nul 2>&1
if errorlevel 1 (
    echo    ERRO: Falha ao definir modelo default.
) else (
    echo    [OK] model.default = nemotron-3.5-super-vl-120b-a12b
)

echo    Salvando HERMES_API_KEY...
setx HERMES_API_KEY "%API_KEY%" >nul 2>&1
if errorlevel 1 (
    echo    AVISO: Nao foi possivel salvar permanentemente.
    echo    Rode manualmente: set HERMES_API_KEY=%API_KEY%
) else (
    echo    [OK] HERMES_API_KEY salva como variavel de ambiente.
)

echo.

REM ========================================================================
REM 4. Teste
REM ========================================================================
echo [4/4] Testando conexao com Nemotron...
set HERMES_API_KEY=%API_KEY%
hermes chat --max-turns 1 -q "Ola, Nemotron" > "%TEMP%\nemotron_teste.txt" 2>&1
if errorlevel 1 (
    echo    AVISO: Teste nao completou.
    echo    Veja o arquivo: %TEMP%\nemotron_teste.txt
) else (
    echo    [OK] Teste concluido.
    echo    Resposta:
    type "%TEMP%\nemotron_teste.txt"
)

echo.
echo ========================================================================
echo  RESUMO
echo ========================================================================
echo Provedor:   custom (Nemotron / NVIDIA)
echo Base URL:   https://integrate.api.nvidia.com/v1
echo Modelo:     nemotron-3.5-super-vl-120b-a12b
echo API KEY:    salva em HERMES_API_KEY
echo.
echo ABRA UM NOVO TERMINAL E RODE:
echo    hermes chat -q "Ola, Nemotron"
echo.
echo Caso nao funcione, rode manualmente:
echo    set HERMES_API_KEY=sua_chave_aqui
echo    hermes config set model.provider custom
echo    hermes config set model.base_url https://integrate.api.nvidia.com/v1
echo    hermes config set model.default nemotron-3.5-super-vl-120b-a12b
echo.
pause
