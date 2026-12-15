@echo off
chcp 65001 >nul

title DOUTOR-HERMES-LOCAL - Diagnostico Avancado
echo ========================================================================
echo  DOUTOR-HERMES-LOCAL - DIAGNOSTICO AVANCADO E REPARACAO RESIDUAL
echo ========================================================================
echo  Analisa o log do REPARAR e corrige problemas restantes
echo  Objetivo: Instancia Hermes 100% LOCAL (sem Nous, sem nuvem, sem tokens)
echo ========================================================================

set LOG_REPARO=%USERPROFILE%\Desktop\HERMES_REPARO_LOG.txt
set LOG_DOUTOR=%USERPROFILE%\Desktop\DOUTOR-HERMES-LOCAL_LOG.txt

echo Iniciando diagnostico em %DATE% %TIME% > "%LOG_DOUTOR%"
echo Maquina: %COMPUTERNAME% >> "%LOG_DOUTOR%"
echo. >> "%LOG_DOUTOR%"

set ERROS=0
set AVISOS=0
set CORRIGIDOS=0

echo [1/5] Verificando se log do reparador existe...
if not exist "%LOG_REPARO%" (
    echo [ERRO] Log nao encontrado: %LOG_REPARO%
    echo Log nao encontrado. >> "%LOG_DOUTOR%"
    set /a ERROS+=1
) else (
    echo [OK] Log encontrado.
    echo Log encontrado. >> "%LOG_DOUTOR%"
)

echo [2/5] Corrigindo configuracao do Hermes (forcar 100% local)...
echo >> Ajustando model.provider para custom...
hermes config set model.provider custom >nul 2>&1
if not errorlevel 1 (
    echo [OK] model.provider = custom
    echo model.provider=custom >> "%LOG_DOUTOR%"
    set /a CORRIGIDOS+=1
) else (
    echo [ERRO] Falha ao definir model.provider.
    set /a ERROS+=1
)

echo >> Ajustando model.base_url para http://localhost:11434/v1...
hermes config set model.base_url http://localhost:11434/v1 >nul 2>&1
if not errorlevel 1 (
    echo [OK] model.base_url = http://localhost:11434/v1
    echo model.base_url=localhost:11434/v1 >> "%LOG_DOUTOR%"
    set /a CORRIGIDOS+=1
) else (
    echo [ERRO] Falha ao definir model.base_url.
    set /a ERROS+=1
)

echo [3/5] Limpando banco de sessoes (erro de contexto)...
if exist "%LOCALAPPDATA%\hermes\state.db" (
    echo Banco encontrado, limpando...
    del "%LOCALAPPDATA%\hermes\state.db" >nul 2>&1
    del "%LOCALAPPDATA%\hermes\state.db-wal" >nul 2>&1
    del "%LOCALAPPDATA%\hermes\state.db-shm" >nul 2>&1
    if not exist "%LOCALAPPDATA%\hermes\state.db" (
        echo [OK] Banco limpo.
        echo Banco limpo. >> "%LOG_DOUTOR%"
        set /a CORRIGIDOS+=1
    ) else (
        echo [AVISO] Nao foi possivel apagar (em uso?).
        echo Nao foi possivel apagar state.db. >> "%LOG_DOUTOR%"
        set /a AVISOS+=1
    )
) else (
    echo [OK] Nenhum banco para limpar.
    echo Nenhum banco para limpar. >> "%LOG_DOUTOR%"
)

echo [4/5] Verificando Ollama e modelos...
where ollama >nul 2>&1
if errorlevel 1 (
    echo [ERRO] Ollama nao esta no PATH.
    echo Ollama nao esta no PATH. >> "%LOG_DOUTOR%"
    set /a ERROS+=1
) else (
    echo [OK] Ollama instalado.
    echo Ollama instalado. >> "%LOG_DOUTOR%"
    curl -s -m 5 http://localhost:11434/api/tags > "%TEMP%\doutor_tags.json" 2>&1
    if errorlevel 1 (
        echo [AVISO] Ollama nao responde. Tentando iniciar...
        start "" ollama serve >nul 2>&1
        timeout /t 5 >nul 2>&1
    )
    echo Modelos instalados: >> "%LOG_DOUTOR%"
    type "%TEMP%\doutor_tags.json" >> "%LOG_DOUTOR%" 2>nul
)

echo [5/5] Teste final Hermes <-> Ollama...
hermes chat --max-turns 1 -q "teste" > "%TEMP%\doutor_teste.txt" 2>&1
if not errorlevel 1 (
    echo [OK] SUCESSO! Hermes respondeu ao Ollama local.
    echo SUCESSO. >> "%LOG_DOUTOR%"
    type "%TEMP%\doutor_teste.txt" >> "%LOG_DOUTOR%" 2>nul
) else (
    echo [ERRO] Hermes nao conseguiu se comunicar com o Ollama.
    echo Falha na comunicacao Hermes-Ollama. >> "%LOG_DOUTOR%"
    set /a ERROS+=1
)

echo.
echo ========================================================================
echo  RELATORIO DO DOUTOR-HERMES-LOCAL
echo ========================================================================
echo Erros: %ERROS%
echo Avisos: %AVISOS%
echo Corrigidos: %CORRIGIDOS%
echo.
echo Log salvo em: %LOG_DOUTOR%
echo.
if %ERROS% gtr 0 (
    echo STATUS: FALHA - Leia o log e siga as instrucoes manuais abaixo.
) else if %AVISOS% gtr 0 (
    echo STATUS: PRONTO COM AVISOS - Teste manualmente.
) else (
    echo STATUS: TUDO OK - HERMES 100% LOCAL FUNCIONANDO
)
echo.
echo INSTRUCOES MANUAIS se ainda falhar:
echo 1. Feche todos os terminais.
echo 2. Rode: ollama serve
echo 3. Rode: hermes config set model.provider custom
echo 4. Rode: hermes config set model.base_url http://localhost:11434/v1
echo 5. Rode: hermes config set model.default llama3.2:1b
echo 6. Rode: del "%LOCALAPPDATA%\hermes\state.db*"
echo 7. Teste: hermes chat -q "Ola, Hermes"
echo.
pause
