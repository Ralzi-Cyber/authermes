@echo off
chcp 65001 >nul

title CONFIGURAR HERMES - NEMOTRON NVIDIA
echo ========================================================================
echo  CONFIGURACAO HERMES - PROVEDOR NEMOTRON / NVIDIA
echo ========================================================================
echo.
echo ATENCAO: Provedor EXTERNO (NVIDIA Nemotron).
echo           Requer internet, API key e pode gerar custos/limites de tokens.
echo           Verifique os termos no portal da NVIDIA.
echo.

REM ========================================================================
REM 1. TESTAR URLs CANDIDATAS DA NVIDIA
REM ========================================================================
echo [1/4] Testando URLs da API Nemotron na NVIDIA...

set "CANDIDATAS=^
https://integrate.api.nvidia.com/v1 ^|^
https://api.nvidia.com/v1 ^|^
https://build.nvidia.com/api/v1 ^|^
https://nim.api.nvidia.com/v1 ^|^
https://api.nim.nvidia.com/v1"

set "URL_ENCONTRADA="

for %%u in (%CANDIDATAS%) do (
    echo    Testando %%u ...
    curl -s -o nul -w "%%{http_code}" -m 8 --connect-timeout 5 "%%u" > "%TEMP%\code.txt" 2>&1
    set /p CODE=<%TEMP%\code.txt
    if "%CODE%"=="200" (
        echo    [OK] %%u respondeu (HTTP 200)
        set "URL_ENCONTRADA=%%u"
        goto :tem_url
    ) else if "%CODE%"=="401" (
        echo    [AVISO] %%u respondeu (HTTP 401 - precisa de API key)
        if not defined URL_ENCONTRADA set "URL_ENCONTRADA=%%u"
    ) else if "%CODE%"=="403" (
        echo    [AVISO] %%u respondeu (HTTP 403 - proibido)
    ) else (
        echo    [FALHA] %%u (HTTP %CODE% ou sem resposta)
    )
)

:tem_url

if defined URL_ENCONTRADA (
    echo.
    echo [OK] URL selecionada: %URL_ENCONTRADA%
) else (
    echo.
    echo [ERRO] Nenhuma URL candidata respondeu automaticamente.
    echo.
    set /p URL_ENCONTRADA="Cole aqui a URL da API Nemotron (ex: https://integrate.api.nvidia.com/v1): "
    if "%URL_ENCONTRADA%"=="" (
        echo [ERRO] URL nao informada. Abortando.
        pause
        exit /b 1
    )
)

REM Remover barra final
if "%URL_ENCONTRADA:~-1%"=="/" set "URL_ENCONTRADA=%URL_ENCONTRADA:~0,-1%"

REM ========================================================================
REM 2. SOLICITAR API KEY
REM ========================================================================
echo.
set "API_KEY="
set /p API_KEY="Informe seu token API da NVIDIA (Nemotron): "
if "%API_KEY%"=="" (
    echo [ERRO] API key nao informada. Abortando.
    pause
    exit /b 1
)

REM ========================================================================
REM 3. CONFIGURAR HERMES
REM ========================================================================
echo.
echo [2/4] Configurando Hermes...
hermes config set model.provider custom >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Falha ao definir model.provider
) else (
    echo [OK] model.provider = custom
)

echo [3/4] Definindo base URL...
hermes config set model.base_url "%URL_ENCONTRADA%" >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Falha ao definir model.base_url
) else (
    echo [OK] model.base_url = %URL_ENCONTRADA%
)

echo [4/4] Definindo modelo Nemotron...
hermes config set model.default "nemotron-3.5-super-vl-120b-a12b" >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Falha ao definir modelo default
) else (
    echo [OK] model.default = nemotron-3.5-super-vl-120b-a12b
)

REM ========================================================================
REM 4. INSTRUCOES DE AUTENTICACAO
REM ========================================================================
echo.
echo ========================================================================
echo  AUTENTICACAO - API KEY
echo ========================================================================
echo O Hermes precisa da variavel de ambiente HERMES_API_KEY para se
echo autenticar na NVIDIA.
echo.
echo Execute este comando no terminal ANTES de usar o Hermes:
echo    set HERMES_API_KEY=%API_KEY%
echo.
echo Para tornar permanente (variavel de ambiente do sistema):
echo    setx HERMES_API_KEY "%API_KEY%"
echo.
echo Ou adicione ao arquivo .env do Hermes:
echo    HERMES_API_KEY=%API_KEY%
echo.

REM ========================================================================
REM 5. TESTE
REM ========================================================================
echo [TESTE] Enviando mensagem de teste ao Nemotron...
set "HERMES_API_KEY=%API_KEY%"
hermes chat --max-turns 1 -q "Ola, Nemotron" > "%TEMP%\nemotron_teste.txt" 2>&1
if errorlevel 1 (
    echo [AVISO] Teste nao completou.
    echo Verifique: %TEMP%\nemotron_teste.txt
) else (
    echo [OK] Teste concluido.
    type "%TEMP%\nemotron_teste.txt"
)

echo.
echo ========================================================================
echo  RESUMO
echo ========================================================================
echo Provedor: custom (Nemotron / NVIDIA)
echo Base URL: %URL_ENCONTRADA%
echo Modelo: nemotron-3.5-super-vl-120b-a12b
echo API Key: fornecida pelo usuario
echo.
echo LIMITE DE TOKENS: verifique no portal da NVIDIA (build.nvidia.com ou
echo integrate.api.nvidia.com). Nao sei os valores exatos (cota diaria,
echo reset, custo por token).
echo.
pause
