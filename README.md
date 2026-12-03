# explora-o-ia

Código e automações do projeto pessoal **Exploração IA**: aprender ferramentas de IA e criar sistemas autónomos úteis (começando pela bolsa de valores, só para aprender e observar).

Os textos, conceitos e o estado do projeto vivem no **projeto Claude "Exploração IA"** (não se duplicam aqui). Este repositório guarda só **código**.

> Este repositório é **público**. Nunca entra aqui: chaves, palavras-passe, posições, valores de carteira ou dados pessoais.

## Pastas
- `A-acompanhar/` — Vertente A: notícias, calendário e preços, num resumo curto e com fontes.
- `B-laboratorio/` — Vertente B: histórico e backtests (ainda não iniciada).
- `C-cruzamento/` — Vertente C: classificar e cruzar dados (ainda não iniciada).
- `comum/` — código partilhado (por agora, a regra "número sem fonte e data não entra").
- `tests/` — testes automáticos.
- `.devcontainer/` — receita do Codespaces (um Linux com Python no browser).
- `.github/workflows/` — automações (só com arranque manual por agora).

## Como abrir o Linux no browser (Codespaces)
1. No GitHub (browser do tablet), abre este repositório.
2. Toca no botão verde **Code**, separador **Codespaces**, e **Create codespace on main**.
3. Espera 1–2 minutos. Abre-se um editor com terminal Linux, já com Python.
4. Para testar: no terminal, escreve `pytest` e carrega em Enter.

Nota: ainda **não testámos** o Codespaces no tablet. O conforto no ecrã tátil é uma dúvida. O plano grátis tem um limite mensal de horas **[confirmar nas definições de faturação do GitHub]**. Quando acabares, para o codespace para não gastar horas.

## Como experimentar a Vertente A (sem internet, sem custos)
```
python A-acompanhar/resumo.py A-acompanhar/dados.exemplo.csv
```
Os dados do exemplo são **inventados** e estão marcados como tal.

## Regras
Ver `CLAUDE.md`. Em resumo: sem chaves no código, workflows só manuais, sem ordens de compra/venda, e a IA pode errar com confiança. Isto **não é aconselhamento financeiro**.
