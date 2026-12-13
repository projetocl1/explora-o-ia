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
- A FMP grátis não chega para o estudo. Preços passam para a Tiingo: função `recolha-tiingo` publicada e fonte `tiingo_precos_estudo_eventos` criada; segredo `TIINGO_API_KEY` guardado no Supabase. Carga de 2026-12-13: 40 de 40 ações, 46 875 dias (2021-12 a 2026-12), incluindo as compradas (BLUE, HZNP, IMGN, KRTX, SGEN) até à data em que saíram da bolsa.
- Datas de resultados: 913 datas (8-K com o item 2.02) das 40 empresas, 2021-06 a 2026-12, em `agenda` (tipo `resultados`, fonte `sec`), com a hora de entrada na SEC. Programa: `ferramentas/sec_resultados.py`.
- Palavras-chave (pesquisa de texto da SEC, `efts.sec.gov`): 703 relatórios 8-K com «PDUFA», «topline» ou «complete response letter». A maioria são comunicados de resultados. Programa: `ferramentas/sec_palavras.py`. Ainda não gravados: o valor está nas datas de decisão escritas dentro dos textos, a extrair a seguir.
- Limite: os resultados de ensaios muitas vezes não saem em 8-K (a Moderna não entregou nenhum 8-K no dia do ensaio de fase 3, 19-08-2026). Para isso são precisos os comunicados de imprensa.
- A lista de empresas atual deixa de fora as que faliram ou foram compradas (viés de sobrevivência). O estudo preparado inclui algumas compradas (HZNP, IMGN, KRTX, SGEN) para o reduzir, se a FMP tiver os seus dados.
- A função aceita pedidos de quem tiver a chave pública (anon) do projeto. Melhorar depois: exigir que `fontes.ativo` seja verdadeiro ou um segredo próprio no pedido.
- Catalisadores classificados (2026-12-13): 595 datas de 8-K com frases exatas (ensaio positivo/negativo, aprovação/recusa da FDA, fusão, oferta de ações) em `agenda` (tipo `catalisador_sec`, categoria no início da nota: maiúscula = 8-K fora de resultados, minúscula = frase dentro de um comunicado de resultados). Programa: `ferramentas/sec_categorias.py`. Limites: a frase pode citar um evento antigo (ex.: a AXSM repete «complete response letter» em 31 relatórios) e «Agreement and Plan of Merger» aparece também quando a empresa é a compradora. Os veredictos dos testes estão em `notas` (hipóteses E-*, X1–X4, H8, H11).
- Notícias GDELT (2026-12-13): a pesquisa simples (`api.gdeltproject.org`) recusa tanto este ambiente como o Supabase (endereços partilhados na nuvem). Os ficheiros completos com nomes de empresas (GKG) têm ~700 MB por dia: inviáveis. Usa-se o ficheiro leve «export» (~12 MB/dia, `ferramentas/gdelt_dia.sh`), procurando o nome da empresa no endereço da notícia. Numa amostra de 24 movimentos sem 8-K, 19 não tinham nenhuma notícia: cobre mal biotech pequena. Serve para notícias gerais e do setor, não como fonte principal de comunicados de empresas.
- Todos os 8-K das 40 empresas (2456, com itens) recolhidos com `ferramentas/sec_8k_todos.py`; usados só para análise, não gravados na base.
