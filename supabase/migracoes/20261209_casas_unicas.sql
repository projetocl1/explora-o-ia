-- 2026-12-09 — Casas únicas (projeto Supabase "Bolsa").
-- Já aplicada. Guardada aqui como histórico.
-- Os princípios passam a viver só no documento "Fundamentos do sistema" (Claude)
-- e as decisões do sistema só no "Registo de decisões do sistema".
-- Aqui ficam só os parâmetros que uma automação lê, e um ponteiro para cada casa.

delete from public.configuracao
 where chave in ('mundo.regras', 'sistema.principio_referencia', 'sistema.principios_referencia');

update public.configuracao
   set valor = jsonb_build_object(
         'principios', 'Claude: documento Fundamentos do sistema',
         'decisoes_do_sistema', 'Claude: documento Registo de decisoes do sistema',
         'conhecimento_e_evidencia', 'Claude: documento Ponto de referencia',
         'codigo_estrutura_e_decisoes_tecnicas', 'GitHub: repositorio do mundo',
         'dados_e_parametros', 'Supabase: esta base',
         'vistas_e_relatorios', 'Docs e artefactos (leem dos dados)'),
       descricao = 'Onde vive cada tipo de coisa (uma casa por tipo). Aponta, nao copia.',
       atualizado_em = now()
 where chave = 'sistema.fonte_da_verdade';

update public.configuracao
   set valor = jsonb_set(valor, '{ler_limites_antes_de_agendar}', '"tabela limites_servicos"'::jsonb),
       atualizado_em = now()
 where chave = 'automacao.politica';

comment on table public.projetos is 'Arvore de projetos: uma raiz por mundo e subprojetos ilimitados via pai_id. Criar um subprojeto = inserir uma linha.';
comment on table public.agenda is 'Tudo o que tem data. titulo_neutro e o texto que pode sair do sistema (calendario, avisos), sem montantes nem detalhes. importancia 1 baixa, 2 media, 3 alta.';
