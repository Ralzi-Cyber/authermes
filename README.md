# Projetos criados com o Hermes Agent

Este repositório reúne scripts, logs e materiais gerados com o auxílio do **Hermes Agent** (Nous Research) no ambiente da Logos Serviços.

## Estrutura

```
Arquivos bat/          Scripts em lote para Windows
Logs/                  Logs de execução e diagnósticos
Office/                Apresentações e documentos
```

## Arquivos incluídos

### Arquivos bat/
- `CONFIGURAR-HERMES-NEMOTRON.bat` — Configuração do Hermes com modelo Nemotron.
- `CONFIGURAR-NEMOTRON.bat` — Configuração do modelo Nemotron local.
- `DOUTOR-HERMES-LOCAL.bat` — Script de diagnóstico/local do Hermes.
- `REPARAR-HERMES-LOCAL.bat` — Script de reparo do ambiente Hermes local.
- `verificador_seguro.bat` — Verificador defensivo educativo (portas TCP 21, 22, 80 e detecção passiva de padrões de erro de SQL Injection em parâmetros GET).

### Logs/
- `DOUTOR-HERMES-LOCAL_LOG.txt` — Log de execução do Doutor Hermes Local.
- `HERMES_REPARO_LOG.txt` — Log de reparo do Hermes local.
- `verificador_seguro.py` — Código-fonte Python do verificador defensivo.

### Office/
- `Hermes_Apresentacao_Logos.pptx` — Apresentação para diretoria/gerência sobre o Hermes Agent (o que é, casos de uso, limitações).

## Aviso de uso

Os scripts aqui contidos são de caráter **educativo e defensivo**. Use apenas em sistemas de sua propriedade ou com autorização explícita por escrito. O Hermes Agent é um assistente de IA e não substitui profissionais de desenvolvimento, segurança ou auditoria. Todo código gerado por IA deve ser revisado por um humano antes de ser usado em produção.

## Como usar

1. Clone este repositório.
2. Execute os scripts `.bat` em um terminal do Windows com Python instalado.
3. Consulte os arquivos `.txt` em `Logs/` para acompanhar execuções anteriores.
