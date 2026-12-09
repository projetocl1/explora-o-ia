-- Estrutura completa da base do mundo 1 (Bolsa), projeto Supabase "Bolsa".
-- Fotografia de 2026-12-09, depois das migrações "limpeza_base_neutra" e "casas_unicas".
--
-- Para que serve: recriar a base num projeto Supabase novo e vazio, se este se perder.
-- Como usar: no projeto novo, abrir o SQL Editor, colar este ficheiro inteiro e correr.
--
-- O que NÃO está aqui:
--   - dados: as tabelas estão vazias; os limites dos serviços vivem só no Supabase;
--   - segredos: a chave Tiingo fica só nos segredos do Supabase;
--   - o que o próprio Supabase cria (esquemas auth e storage, extensões de base);
--   - as extensões pg_cron e pg_net: estão instaladas mas sem uso desde a limpeza.
--
-- Verificado a 2026-12-09: este ficheiro corre sem erros numa base Postgres vazia, e a
-- assinatura da estrutura resultante é igual à do projeto real
-- (ver docs/decisoes/0002-estrutura-no-github.md).
-- Mudanças futuras: cada uma num ficheiro em supabase/migracoes/, e este ficheiro atualizado.

begin;

-- 1. Tabelas -----------------------------------------------------------------

create table public.configuracao (
  chave text not null,
  valor jsonb not null,
  descricao text,
  atualizado_em timestamp with time zone default now() not null,
  constraint configuracao_pkey PRIMARY KEY (chave)
);

create table public.limites_servicos (
  id bigint generated always as identity not null,
  servico text not null,
  recurso text not null,
  limite numeric,
  unidade text,
  periodo text,
  plano text,
  plano_confirmado boolean default false not null,
  fonte_url text,
  verificado_em date default CURRENT_DATE not null,
  nota text,
  constraint limites_servicos_pkey PRIMARY KEY (id),
  constraint limites_servicos_servico_recurso_key UNIQUE (servico, recurso)
);

create table public.projetos (
  id uuid default gen_random_uuid() not null,
  slug text not null,
  nome text not null,
  pai_id uuid,
  descricao text,
  estado text default 'ativo'::text not null,
  parametros jsonb default '{}'::jsonb not null,
  criado_em timestamp with time zone default now() not null,
  constraint projetos_pkey PRIMARY KEY (id),
  constraint projetos_slug_key UNIQUE (slug),
  constraint projetos_estado_check CHECK ((estado = ANY (ARRAY['ativo'::text, 'pausado'::text, 'arquivado'::text])))
);

create table public.itens (
  id uuid default gen_random_uuid() not null,
  projeto_id uuid not null,
  tipo text not null,
  codigo text,
  nome text not null,
  dados jsonb default '{}'::jsonb not null,
  ativo boolean default true not null,
  criado_em timestamp with time zone default now() not null,
  constraint itens_pkey PRIMARY KEY (id),
  constraint itens_projeto_id_tipo_codigo_key UNIQUE (projeto_id, tipo, codigo)
);

create table public.fontes (
  id uuid default gen_random_uuid() not null,
  projeto_id uuid not null,
  nome text not null,
  tipo text not null,
  config jsonb default '{}'::jsonb not null,
  frequencia text,
  ativo boolean default true not null,
  ultima_execucao timestamp with time zone,
  ultimo_estado text,
  constraint fontes_pkey PRIMARY KEY (id),
  constraint fontes_projeto_id_nome_key UNIQUE (projeto_id, nome)
);

create table public.agenda (
  id uuid default gen_random_uuid() not null,
  projeto_id uuid not null,
  item_id uuid,
  tipo text not null,
  titulo text not null,
  titulo_neutro text,
  data date not null,
  data_fim date,
  confirmado boolean default false not null,
  importancia smallint default 2 not null,
  fonte text,
  nota text,
  no_calendario boolean default true not null,
  criado_em timestamp with time zone default now() not null,
  constraint agenda_pkey PRIMARY KEY (id),
  constraint agenda_importancia_check CHECK (((importancia >= 1) AND (importancia <= 3)))
);

create table public.conhecimento (
  id uuid default gen_random_uuid() not null,
  projeto_id uuid not null,
  tema text not null,
  regra text not null,
  fonte_url text not null,
  verificado_em date not null,
  rever_em date,
  confianca smallint default 2 not null,
  tags text[] default '{}'::text[] not null,
  criado_em timestamp with time zone default now() not null,
  constraint conhecimento_pkey PRIMARY KEY (id),
  constraint conhecimento_confianca_check CHECK (((confianca >= 1) AND (confianca <= 3))),
  constraint conhecimento_fonte_url_check CHECK ((length(TRIM(BOTH FROM fonte_url)) > 0))
);

create table public.execucoes (
  id bigint generated always as identity not null,
  fonte_id uuid,
  inicio timestamp with time zone default now() not null,
  fim timestamp with time zone,
  estado text default 'a_correr'::text not null,
  linhas integer,
  erro text,
  constraint execucoes_pkey PRIMARY KEY (id),
  constraint execucoes_estado_check CHECK ((estado = ANY (ARRAY['a_correr'::text, 'ok'::text, 'erro'::text])))
);

create table public.notas (
  id uuid default gen_random_uuid() not null,
  projeto_id uuid not null,
  item_id uuid,
  tipo text not null,
  texto text not null,
  estado text default 'aberta'::text not null,
  evidencia text,
  criado_em timestamp with time zone default now() not null,
  revisto_em timestamp with time zone,
  constraint notas_pkey PRIMARY KEY (id),
  constraint notas_estado_check CHECK ((estado = ANY (ARRAY['aberta'::text, 'confirmada'::text, 'refutada'::text, 'arquivada'::text]))),
  constraint notas_tipo_check CHECK ((tipo = ANY (ARRAY['hipotese'::text, 'decisao'::text, 'analise'::text, 'pergunta'::text])))
);

create table public.registos (
  id bigint generated always as identity not null,
  item_id uuid not null,
  data date not null,
  valor numeric,
  unidade text,
  fonte text not null,
  dados jsonb default '{}'::jsonb not null,
  criado_em timestamp with time zone default now() not null,
  constraint registos_pkey PRIMARY KEY (id),
  constraint registos_item_id_data_fonte_key UNIQUE (item_id, data, fonte),
  constraint registos_fonte_check CHECK ((length(TRIM(BOTH FROM fonte)) > 0))
);

-- 2. Ligações entre tabelas (chaves estrangeiras) -----------------------------

alter table public.agenda add constraint agenda_item_id_fkey FOREIGN KEY (item_id) REFERENCES itens(id) ON DELETE SET NULL;
alter table public.agenda add constraint agenda_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.conhecimento add constraint conhecimento_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.execucoes add constraint execucoes_fonte_id_fkey FOREIGN KEY (fonte_id) REFERENCES fontes(id) ON DELETE SET NULL;
alter table public.fontes add constraint fontes_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.itens add constraint itens_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.notas add constraint notas_item_id_fkey FOREIGN KEY (item_id) REFERENCES itens(id) ON DELETE SET NULL;
alter table public.notas add constraint notas_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.projetos add constraint projetos_pai_id_fkey FOREIGN KEY (pai_id) REFERENCES projetos(id) ON DELETE RESTRICT;
alter table public.registos add constraint registos_item_id_fkey FOREIGN KEY (item_id) REFERENCES itens(id) ON DELETE CASCADE;

-- 3. Índices -------------------------------------------------------------------

CREATE INDEX agenda_data_idx ON public.agenda USING btree (data);
CREATE INDEX itens_projeto_idx ON public.itens USING btree (projeto_id);
CREATE INDEX projetos_pai_idx ON public.projetos USING btree (pai_id);

-- 4. Vistas (security_invoker: respeitam a segurança por linha de quem consulta) -

create view public.v_conhecimento_a_rever with (security_invoker=true) as
 SELECT id,
    projeto_id,
    tema,
    verificado_em,
    rever_em,
    confianca
   FROM conhecimento
  WHERE rever_em IS NOT NULL AND rever_em <= CURRENT_DATE;

create view public.v_projetos_caminho with (security_invoker=true) as
 WITH RECURSIVE arvore AS (
         SELECT projetos.id,
            projetos.slug,
            projetos.nome,
            projetos.pai_id,
            projetos.estado,
            projetos.slug AS caminho,
            0 AS nivel
           FROM projetos
          WHERE projetos.pai_id IS NULL
        UNION ALL
         SELECT p.id,
            p.slug,
            p.nome,
            p.pai_id,
            p.estado,
            (a.caminho || '/'::text) || p.slug,
            a.nivel + 1
           FROM projetos p
             JOIN arvore a ON p.pai_id = a.id
        )
 SELECT id,
    slug,
    nome,
    pai_id,
    estado,
    caminho,
    nivel
   FROM arvore;

-- 5. Comentários (explicam cada tabela a quem a abrir) --------------------------

comment on table public.agenda is 'Tudo o que tem data. titulo_neutro e o texto que pode sair do sistema (calendario, avisos), sem montantes nem detalhes. importancia 1 baixa, 2 media, 3 alta.';
comment on table public.configuracao is 'Parametros do sistema. As automacoes leem daqui: mudar um valor muda o comportamento sem refazer a automacao.';
comment on table public.conhecimento is 'Regras e conceitos com fonte e data de verificacao. Sem fonte nao entra. confianca 1 baixa, 3 alta. rever_em marca quando voltar a confirmar.';
comment on table public.execucoes is 'Registo de cada corrida de uma fonte, para sabermos se o sistema esta saudavel.';
comment on table public.fontes is 'De onde vem a informacao e com que frequencia. A recolha le daqui, sem nomes escritos no codigo.';
comment on table public.itens is 'O que acompanhamos, de qualquer tipo (acao, obrigacao, prestacao, meta...). O tipo e texto livre; os detalhes ficam em dados.';
comment on table public.notas is 'Hipoteses, decisoes, analises e perguntas. Registar antes do resultado, rever depois.';
comment on table public.projetos is 'Arvore de projetos: uma raiz por mundo e subprojetos ilimitados via pai_id. Criar um subprojeto = inserir uma linha.';
comment on table public.registos is 'Valores ao longo do tempo (preco, saldo, gasto). Sem fonte e data nao entra.';

-- 6. Segurança por linha (RLS): ligada em todas as tabelas e sem políticas, -----
--    por isso ninguém de fora lê nada. Abrir acesso = criar uma política, numa migração.

alter table public.agenda enable row level security;
alter table public.configuracao enable row level security;
alter table public.conhecimento enable row level security;
alter table public.execucoes enable row level security;
alter table public.fontes enable row level security;
alter table public.itens enable row level security;
alter table public.limites_servicos enable row level security;
alter table public.notas enable row level security;
alter table public.projetos enable row level security;
alter table public.registos enable row level security;

-- 7. Valores iniciais (cópia de 2026-12-09; a verdade está no Supabase) ---------

insert into public.configuracao (chave, valor, descricao) values ('automacao.politica', '{"se_usar_ia": "cache de contexto repetido, lote para trabalho que pode esperar, modelo pequeno por defeito", "recolha_sem_ia": true, "estimar_custo_antes": true, "ia_so_para_julgamento": true, "validar_dados_na_entrada": true, "agendar_so_com_autorizacao": true, "verificar_depois_de_gravar": true, "ler_limites_antes_de_agendar": "tabela limites_servicos", "token_github_so_leitura_por_defeito": true}'::jsonb, 'Como se decide e se agenda uma automacao');
insert into public.configuracao (chave, valor, descricao) values ('mundo.proposito', '"Bolsa: proposito a definir."'::jsonb, 'Para que serve este mundo');
insert into public.configuracao (chave, valor, descricao) values ('sistema.fonte_da_verdade', '{"principios": "Claude: documento Fundamentos do sistema", "dados_e_parametros": "Supabase: esta base", "decisoes_do_sistema": "Claude: documento Registo de decisoes do sistema", "vistas_e_relatorios": "Docs e artefactos (leem dos dados)", "conhecimento_e_evidencia": "Claude: documento Ponto de referencia", "codigo_estrutura_e_decisoes_tecnicas": "GitHub: repositorio do mundo"}'::jsonb, 'Onde vive cada tipo de coisa (uma casa por tipo). Aponta, nao copia.');
insert into public.configuracao (chave, valor, descricao) values ('sistema.molde_versao', '"1"'::jsonb, 'Versao do molde generico. Subir quando a estrutura mudar.');
insert into public.configuracao (chave, valor, descricao) values ('sistema.projeto_raiz', '"bolsa"'::jsonb, 'Slug do projeto principal desta base.');

insert into public.projetos (id, slug, nome, pai_id, descricao, estado, parametros) values ('6b9c029a-c34b-4054-ba18-025fdc643238', 'bolsa', 'Bolsa', NULL, 'Mundo 1: Bolsa. Estrutura e subprojetos a definir.', 'ativo', '{}'::jsonb);

commit;

-- 8. RLS automática (opcional) ----------------------------------------------------
-- Faz com que qualquer tabela nova em public nasça com a segurança por linha ligada.
-- Fica fora da transação: se o projeto novo recusar criar o gatilho por falta de
-- permissão, o resto já ficou gravado; nesse caso, ativar a mesma opção nas
-- definições de base de dados do Supabase.

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$;

revoke all on function public.rls_auto_enable() from public, anon, authenticated;
grant execute on function public.rls_auto_enable() to service_role;

create event trigger ensure_rls on ddl_command_end
  when tag in ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
  execute function public.rls_auto_enable();
