"""Procura palavras-chave nos relatórios 8-K da SEC (pesquisa de texto oficial).

Uso: python3 -I sec_palavras.py <pasta_saida>
Escreve <pasta_saida>/ciks.json e <pasta_saida>/hits.csv (um relatório 8-K por linha e palavra).
"""
import csv
import json
import sys
import time
import urllib.parse
import urllib.request

UA = {"User-Agent": "explora-o-ia research"}
TICKERS = ("ABBV ACAD ALNY AMGN ARWR AXSM BEAM BIIB BLUE BMRN BMY CRSP EXEL FATE GILD HZNP IMGN INCY "
           "INSM IONS JNJ KRTX KRYS LLY MRK MRNA NBIX NTLA NVAX PFE PRTA REGN RVMD RXRX SANA SGEN SRPT "
           "UTHR VKTX VRTX").split()
# Empresas compradas ou retiradas da bolsa: o ticker já não aparece na SEC, procura-se pelo nome.
NOMES = {"HZNP": "Horizon Therapeutics", "IMGN": "ImmunoGen", "KRTX": "Karuna Therapeutics",
         "SGEN": "Seagen", "BLUE": "bluebird bio"}
PALAVRAS = ['"PDUFA"', '"topline"', '"complete response letter"']
INICIO, FIM = "2021-01-01", "2026-12-13"


def pedir(url):
    for tentativa in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception as e:  # rede ou limite: esperar e tentar de novo
            erro = e
            time.sleep(2 ** tentativa)
    raise erro


def cik_de(ticker):
    termo = NOMES.get(ticker, ticker)
    d = pedir("https://efts.sec.gov/LATEST/search-index?" + urllib.parse.urlencode({"keysTyped": termo}))
    for h in d["hits"]["hits"]:
        s = h["_source"]
        tick = (s.get("tickers") or "").split(",")
        if ticker in [t.strip() for t in tick] or (ticker in NOMES and termo.lower() in s["entity"].lower()):
            return h["_id"].zfill(10), s["entity"]
    return None, None


def main(saida):
    ciks = {}
    for t in TICKERS:
        ciks[t] = cik_de(t)
        time.sleep(0.2)
    json.dump(ciks, open(f"{saida}/ciks.json", "w"), indent=1)
    em_falta = [t for t, (c, _) in ciks.items() if not c]
    print("CIK em falta:", em_falta or "nenhum")

    linhas = {}
    for t, (cik, _) in ciks.items():
        if not cik:
            continue
        for p in PALAVRAS:
            inicio = 0
            while True:
                q = {"q": p, "forms": "8-K", "dateRange": "custom", "startdt": INICIO, "enddt": FIM,
                     "ciks": cik, "from": inicio}
                d = pedir("https://efts.sec.gov/LATEST/search-index?" + urllib.parse.urlencode(q))
                hits = d["hits"]["hits"]
                for h in hits:
                    s = h["_source"]
                    chave = (t, p, s["adsh"])
                    if chave not in linhas:
                        linhas[chave] = {"ticker": t, "palavra": p.strip('"'), "data": s["file_date"],
                                         "itens": " ".join(s.get("items") or []), "adsh": s["adsh"],
                                         "documento": h["_id"].split(":", 1)[-1]}
                time.sleep(0.15)
                inicio += len(hits)
                if not hits or inicio >= d["hits"]["total"]["value"]:
                    break
    with open(f"{saida}/hits.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["ticker", "palavra", "data", "itens", "adsh", "documento"])
        w.writeheader()
        for l in sorted(linhas.values(), key=lambda x: (x["ticker"], x["data"])):
            w.writerow(l)
    print("relatórios 8-K encontrados:", len(linhas))


if __name__ == "__main__":
    main(sys.argv[1])
