#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Verificador defensivo educativo:
- Checa se portas TCP (21, 22, 80) estao abertas em um host.
- Testa detectar possiveis erros de SQL Injection em parametros GET.

USO APENAS EM SISTEMAS PROPRIOS OU COM AUTORIZACAO EXPLICITA.
"""

import socket
import sys
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed

PORTAS_PADRAO = [21, 22, 80]

PADROES_ERRO_SQL = [
    "you have an error in your sql syntax",
    "warning: mysql",
    "postgresql query failed",
    "pg_query",
    "ora-00933",
    "ora-01756",
    "microsoft ole db provider for odbc drivers",
    "microsoft ole db provider for sql server",
    "unclosed quotation mark",
    "sqlstate",
    "syntax error",
    "database error",
]


def verificar_porta(host, porta, timeout=2.5):
    """Tenta conexao TCP simples para saber se a porta esta aberta."""
    try:
        with socket.create_connection((host, porta), timeout=timeout) as s:
            return porta, True, ""
    except socket.timeout:
        return porta, False, "timeout"
    except ConnectionRefusedError:
        return porta, False, "recusada"
    except OSError as e:
        return porta, False, str(e)


def escanear_portas(host, portas=PORTAS_PADRAO, timeout=2.5, workers=10):
    resultados = []
    with ThreadPoolExecutor(max_workers=workers) as executor:
        futuros = {
            executor.submit(verificar_porta, host, p, timeout): p for p in portas
        }
        for futuro in as_completed(futuros):
            porta, aberta, motivo = futuro.result()
            resultados.append((porta, aberta, motivo))
    return sorted(resultados, key=lambda x: x[0])


def montar_url_teste(url_base, parametro, payload):
    """Acrescenta um payload de teste ao parametro GET da URL."""
    parsed = urllib.parse.urlparse(url_base)
    params = urllib.parse.parse_qs(parsed.query)
    params[parametro] = payload
    nova_query = urllib.parse.urlencode(params, doseq=True)
    return urllib.parse.urlunparse(
        (parsed.scheme, parsed.netloc, parsed.path,
         parsed.params, nova_query, parsed.fragment)
    )


def testar_sqli_passivo(url, parametro, timeout=5):
    """
    Envia payloads inofensivos em um parametro GET e verifica se a resposta
    contem strings de erro de banco de dados. Nao explora e nao destroi dados.
    """
    payloads = [
        "'",
        '"',
        "' OR '1'='1",
        '" OR "1"="1',
        "1' ORDER BY 1--",
        "1 AND 1=1",
        "1 AND 1=2",
    ]
    achados = []

    for payload in payloads:
        url_teste = montar_url_teste(url, parametro, payload)
        try:
            req = urllib.request.Request(
                url_teste,
                headers={"User-Agent": "Verificador-Seguro/1.0 (educativo)"}
            )
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                corpo = resp.read(20000).decode("utf-8", errors="ignore").lower()
        except Exception:
            continue

        for padrao in PADROES_ERRO_SQL:
            if padrao.lower() in corpo:
                achados.append({
                    "payload": payload,
                    "padrao_encontrado": padrao,
                    "url_teste": url_teste,
                })
                break

    return achados


def main():
    print("=" * 60)
    print(" VERIFICADOR DEFENSIVO EDUCATIVO")
    print(" Use apenas em sistemas seus ou autorizados.")
    print("=" * 60)

    if len(sys.argv) < 2:
        print("\nUso: verificador_seguro.bat <host> [url_com_parametro]")
        print("Exemplo: verificador_seguro.bat 192.168.1.1")
        print('Exemplo com SQLi: verificador_seguro.bat 192.168.1.1 "http://192.168.1.1/page?id=10"')
        sys.exit(1)

    host = sys.argv[1]
    url = sys.argv[2] if len(sys.argv) > 2 else None

    print(f"\n[+] Escaneando portas em {host} ...")
    resultados = escanear_portas(host)
    for porta, aberta, motivo in resultados:
        status = "ABERTA" if aberta else "FECHADA"
        info = f"({motivo})" if not aberta else ""
        print(f"    Porta {porta}: {status} {info}")

    if url:
        print(f"\n[+] Testando possiveis erros de SQL Injection em: {url}")
        parsed = urllib.parse.urlparse(url)
        params = urllib.parse.parse_qs(parsed.query)
        if not params:
            print("    Nenhum parametro GET encontrado na URL para testar.")
        else:
            parametro = list(params.keys())[0]
            print(f"    Parametro testado: {parametro}")
            achados = testar_sqli_passivo(url, parametro)
            if achados:
                print("    POSSIVEIS INDICIOS DE ERRO SQL ENCONTRADOS:")
                for a in achados:
                    print(f"      - Payload: {a['payload']} | Padrao: {a['padrao_encontrado']}")
                print("    Isso nao confirma vulnerabilidade; eh necessario analise manual.")
            else:
                print("    Nenhum padrao de erro de banco detectado nos payloads testados.")

    print("\n[+] Concluido.")


if __name__ == "__main__":
    main()