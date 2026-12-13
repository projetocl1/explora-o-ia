"""Padrões nas datas da SEC das 40 empresas (sem preços).

Uso: python3 -I padroes_sec.py <res2.txt> <hits.csv>
"""
import collections
import csv
import sys

GRUPO = {}
for g, cods in {"grande": "ABBV AMGN BMY GILD JNJ LLY MRK PFE",
                "media": "ALNY BIIB BMRN EXEL INCY MRNA NBIX REGN UTHR VRTX",
                "pequena": "ACAD ARWR AXSM BEAM CRSP FATE INSM IONS KRYS NTLA NVAX RVMD RXRX SANA SRPT VKTX",
                "retirada": "BLUE HZNP IMGN KRTX PRTA SGEN"}.items():
    for c in cods.split():
        GRUPO[c] = g

# 1) Hora dos resultados (UTC): antes da abertura (<13h), depois do fecho (>=20h), durante (resto)
hora = collections.defaultdict(collections.Counter)
mes = collections.Counter()
for bloco in open(sys.argv[1]).read().split(";"):
    t, vals = bloco.split(":")
    for v in vals.split(","):
        h = int(v[8:10])
        k = "antes da abertura" if h < 13 else ("depois do fecho" if h >= 20 else "durante/ambiguo")
        hora[GRUPO[t]][k] += 1
        mes[int(v[4:6])] += 1
print("1) Hora dos resultados por grupo")
for g, c in hora.items():
    tot = sum(c.values())
    print(f"   {g:9s} n={tot:3d} " + ", ".join(f"{k} {100*n/tot:.0f}%" for k, n in c.most_common()))
print("   por mes:", dict(sorted(mes.items())))

# 2) 8-K com palavras-chave FORA dos comunicados de resultados (catalisadores proprios)
r = list(csv.DictReader(open(sys.argv[2])))
fora = [x for x in r if "2.02" not in x["itens"].split()]
dentro = [x for x in r if "2.02" in x["itens"].split()]
print(f"\n2) 8-K com palavras: {len(r)} no total; {len(dentro)} dentro de resultados, {len(fora)} fora (catalisadores)")
pg = collections.defaultdict(collections.Counter)
for x in fora:
    pg[GRUPO[x["ticker"]]][x["palavra"]] += 1
n_emp = collections.Counter(GRUPO.values())
for g in ("grande", "media", "pequena", "retirada"):
    c = pg[g]
    print(f"   {g:9s} ({n_emp[g]} empresas): {sum(c.values())} 8-K fora de resultados -> "
          f"{sum(c.values())/n_emp[g]:.1f} por empresa; {dict(c)}")
itens_fora = collections.Counter(i for x in fora for i in x["itens"].split())
print("   itens desses 8-K:", itens_fora.most_common(6))

# 3) Recusas da FDA (CRL) fora de resultados: quem e quando
crl = sorted({(x["ticker"], x["data"]) for x in fora if x["palavra"] == "complete response letter"})
emp = collections.Counter(t for t, _ in crl)
print(f"\n3) 8-K com 'complete response letter' fora de resultados: {len(crl)}; por empresa: {emp.most_common()}")

# 4) Catalisadores recentes (fora de resultados, desde 2026-09-01)
rec = sorted({(x["data"], x["ticker"], x["palavra"], x["itens"]) for x in fora if x["data"] >= "2026-09-01"})
print("\n4) Catalisadores recentes:")
for x in rec:
    print("  ", *x)
