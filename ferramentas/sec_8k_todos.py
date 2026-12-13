"""Todos os 8-K (data, hora UTC, itens) das empresas do estudo, da SEC, sem chave.
Uso: python3 -I sec_8k_todos.py ciks.json saida.txt AAAA-MM-DD"""
import json, sys, time, urllib.request
UA = {"User-Agent": "explora-o-ia research"}
def pedir(url):
    for t in range(4):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception as e:
            erro = e; time.sleep(2 ** t)
    raise erro
ciks = json.load(open(sys.argv[1])); desde = sys.argv[3]; out = []
for tk, (cik, _) in ciks.items():
    d = pedir(f"https://data.sec.gov/submissions/CIK{cik}.json")
    blocos = [d["filings"]["recent"]] + [pedir(f"https://data.sec.gov/submissions/{x['name']}") for x in d["filings"].get("files", []) if x["filingTo"] >= desde]
    s = set()
    for b in blocos:
        for f, dt, ac, it in zip(b["form"], b["filingDate"], b["acceptanceDateTime"], b["items"]):
            if f in ("8-K", "8-K/A") and dt >= desde:
                s.add((dt, ac[11:16], it))
    out += [f"{tk},{a},{b},{c}" for a, b, c in sorted(s)]
    time.sleep(0.2)
open(sys.argv[2], "w").write("\n".join(out)); print(len(out))
