"""Classifica relatórios 8-K da SEC por tipo de anúncio, com frases exatas (pesquisa de texto oficial).

Uso: python3 -I sec_categorias.py <ciks.json> <saida.txt>
Saída compacta: TICKER:CAT:AAAAMMDD,AAAAMMDD;...  (CAT em minúsculas = dentro de comunicado de resultados)
Categorias: P ensaio positivo, N ensaio negativo, A aprovação FDA, R recusa FDA (CRL),
            C acordo de compra (fusão), F venda de ações (oferta pública).
"""
import json
import sys
import time
import urllib.parse
import urllib.request

UA = {"User-Agent": "explora-o-ia research"}
INICIO, FIM = "2021-06-01", "2026-12-13"
FRASES = {
    "P": ['"met its primary endpoint"', '"met the primary endpoint"', '"achieved statistical significance"'],
    "N": ['"did not meet"', '"failed to meet"', '"did not achieve statistical significance"'],
    "A": ['"FDA approval of"', '"FDA has approved"'],
    "R": ['"complete response letter"'],
    "C": ['"Agreement and Plan of Merger"'],
    "F": ['"underwritten public offering"'],
}


def pedir(url):
    for t in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception as e:
            erro = e
            time.sleep(2 ** t)
    raise erro


def main(ficheiro_ciks, saida):
    ciks = json.load(open(ficheiro_ciks))
    achados = {}  # (ticker, cat) -> {data: dentro_de_resultados}
    for ticker, (cik, _) in ciks.items():
        for cat, frases in FRASES.items():
            for frase in frases:
                inicio = 0
                while True:
                    q = {"q": frase, "forms": "8-K", "dateRange": "custom", "startdt": INICIO, "enddt": FIM,
                         "ciks": cik, "from": inicio}
                    d = pedir("https://efts.sec.gov/LATEST/search-index?" + urllib.parse.urlencode(q))
                    hits = d["hits"]["hits"]
                    for h in hits:
                        s = h["_source"]
                        dentro = "2.02" in (s.get("items") or [])
                        datas = achados.setdefault((ticker, cat), {})
                        datas[s["file_date"]] = datas.get(s["file_date"], True) and dentro
                    time.sleep(0.12)
                    inicio += len(hits)
                    if not hits or inicio >= d["hits"]["total"]["value"]:
                        break
    partes = []
    for (t, cat), datas in sorted(achados.items()):
        for dentro in (False, True):
            ds = sorted(k.replace("-", "") for k, v in datas.items() if v == dentro)
            if ds:
                partes.append(f"{t}:{cat.lower() if dentro else cat}:{','.join(ds)}")
    open(saida, "w").write(";".join(partes))
    total = sum(len(v) for v in achados.values())
    print("datas classificadas:", total)


if __name__ == "__main__":
    main(*sys.argv[1:3])
