#!/bin/bash
# Endereços de notícias de um dia (GDELT, ficheiros "export" de 15 em 15 minutos, ~12 MB/dia, sem chave).
# Uso: gdelt_dia.sh AAAAMMDD 'regex_nomes' saida.txt   -> linhas: AAAAMMDDHHMMSS<TAB>url
# A pesquisa simples do GDELT (api.gdeltproject.org) recusa pedidos de endereços partilhados na nuvem;
# estes ficheiros não têm esse limite. Procura o nome da empresa no endereço da notícia (aproximação).
d=$1; pat=$2; out=$3; tmp=$(mktemp); : > "$out"
for h in $(seq -w 0 23); do for m in 00 15 30 45; do
  f="${d}${h}${m}00"
  curl -s -m 30 "https://data.gdeltproject.org/gdeltv2/${f}.export.CSV.zip" -o "$tmp" || continue
  unzip -p "$tmp" 2>/dev/null | awk -F'\t' '{print $NF}' | grep -iE "$pat" | sort -u | sed "s/^/$f\t/" >> "$out"
done; done
rm -f "$tmp"; sort -u -o "$out" "$out"; wc -l < "$out"
