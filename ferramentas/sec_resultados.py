"""Datas de resultados trimestrais (8-K com o item 2.02) a partir da SEC, sem chave.

Uso: python3 -I sec_resultados.py <ciks.json> <saida.txt> <desde AAAA-MM-DD>
Escreve uma linha compacta: TICKER,AAAA-MM-DD,HH:MM;...  (hora de aceitação na SEC)
"""
import json
import sys
import time
import urllib.request

UA = {"User-Agent": "explora-o-ia research"}


def pedir(url):
    for t in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception as e:
            erro = e
            time.sleep(2 ** t)
    raise erro


def filings(bloco):
    return zip(bloco["form"], bloco["filingDate"], bloco["acceptanceDateTime"], bloco["items"])


def main(ficheiro_ciks, saida, desde):
    ciks = json.load(open(ficheiro_ciks))
    linhas, resumo = [], {}
    for ticker, (cik, _) in ciks.items():
        d = pedir(f"https://data.sec.gov/submissions/CIK{cik}.json")
        blocos = [d["filings"]["recent"]]
        for extra in d["filings"].get("files", []):
            if extra["filingTo"] >= desde:
                blocos.append(pedir(f"https://data.sec.gov/submissions/{extra['name']}"))
                time.sleep(0.15)
        datas = set()
        for b in blocos:
            for form, data, aceite, itens in filings(b):
                if form in ("8-K", "8-K/A") and "2.02" in itens.split(",") and data >= desde:
                    datas.add((data, aceite[11:16]))
        for data, hora in sorted(datas):
            linhas.append(f"{ticker},{data},{hora}")
        resumo[ticker] = len(datas)
        time.sleep(0.15)
    open(saida, "w").write(";".join(linhas))
    print(len(linhas), "datas;", resumo)


if __name__ == "__main__":
    main(*sys.argv[1:4])
