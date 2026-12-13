# 0003 — Fontes de dados do estudo de eventos (±20% em 10 sessões)

**Data:** 2026-12-13 · **Estado:** aceite (EUA, custo zero)

## Contexto
Objetivo: encontrar movimentos de ±20% em 10 sessões, ver o que veio antes (preço, volume, resultados, notícias, factos oficiais) e comparar com dias normais.
As ligações ao Claude (Alpha Vantage, FMP) põem cada linha de preço no contexto do Claude: servem para consultas soltas, não para anos de dados.

## Decisão
- **Mercado:** EUA. **Custo:** zero.
- **Chaves:** só nos segredos do Supabase. Não ficam no ambiente do Claude nem no código.
- **Preços e datas de resultados:** FMP, recolhidos pela função `recolha-fmp` do Supabase (código em `supabase/funcoes/recolha-fmp/`), que grava em `registos` e `agenda`. Arranque manual.
- **Factos oficiais:** SEC EDGAR (`data.sec.gov`), sem chave.
- **Notícias:** GDELT, ficheiros de 15 em 15 minutos (`data.gdeltproject.org`).
- **Economia:** FRED, ficheiros CSV sem chave (`fred.stlouisfed.org`).
- **Lista de empresas e setores:** `datasets/s-and-p-500-companies` no GitHub (só a lista atual).
- **Ambiente do Claude:** `explora-o-ia`, separado do ambiente geral, abre só estes endereços.

## Verificado a 2026-12-13
- SEC: responde com um nome de cliente genérico, sem email. Confirmou que a IBM não publicou nada entre 19 nov e 11 dez de 2026.
- FRED: o índice S&P 500 diário dos últimos 10 anos descarrega sem chave.
- GDELT: a pesquisa simples (`api.gdeltproject.org`) recusa os pedidos (limite de 1 pedido a cada 5 segundos, que parece contar para todo o endereço partilhado). Os ficheiros grandes funcionam.
- FMP (com a chave já no Supabase): o plano da conta só dá preços de **4 das 40** ações do estudo (ABBV, JNJ, MRNA, PFE) e recusa as datas de resultados (erro 402). Ficaram gravados 5 anos dessas 4 ações em `registos`.

## Consequências
- A FMP grátis não chega para o estudo. Próxima fonte de preços proposta: Tiingo, com a chave também nos segredos do Supabase.
- Datas de resultados: tirar da SEC (relatórios 8-K com o item 2.02, que anunciam resultados), sem chave.
- A lista de empresas atual deixa de fora as que faliram ou foram compradas (viés de sobrevivência). O estudo preparado inclui algumas compradas (HZNP, IMGN, KRTX, SGEN) para o reduzir, se a FMP tiver os seus dados.
- A função aceita pedidos de quem tiver a chave pública (anon) do projeto. Melhorar depois: exigir que `fontes.ativo` seja verdadeiro ou um segredo próprio no pedido.
