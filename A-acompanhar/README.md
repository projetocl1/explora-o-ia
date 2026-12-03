# Vertente A — Acompanhar

Observar e avisar: um resumo curto, só de leitura, com fonte e data em cada número.

A descrição completa e o estado estão no projeto Claude, na pasta `2-projeto-bolsa/A-acompanhar/`.

## O que há aqui
- `resumo.py` — transforma uma tabela de observações num resumo de até 5 linhas.
- `dados.exemplo.csv` — dados **inventados**, só para experimentar.

## Formato da tabela (CSV)
`ativo,descricao,valor,fonte,data` (data no formato AAAA-MM-DD).
Linhas sem fonte ou sem data são **recusadas**, nunca entram no resumo.

## Ainda não existe
Recolha automática de preços e notícias. As fontes gratuitas ainda não foram verificadas.
