-- Assinatura da estrutura da base (verificação).
-- Para que serve: confirmar que duas bases têm a mesma estrutura, por exemplo a base
-- real e uma recriada com estrutura.sql. Mesmas assinaturas = mesma estrutura.
-- Como usar: correr no SQL Editor de cada base e comparar as linhas (categoria, número, assinatura).
-- As linhas seed_cfg e seed_proj mudam sempre que os valores da configuração mudam.
-- Valores de referência: docs/decisoes/0002-estrutura-no-github.md.

with s as (
  select 'cols' as cat, format('%s.%s|%s|%s|%s|%s', c.relname, a.attname, format_type(a.atttypid, a.atttypmod), a.attnotnull, a.attidentity, coalesce(pg_get_expr(ad.adbin, ad.adrelid), '')) as x
  from pg_attribute a join pg_class c on c.oid = a.attrelid join pg_namespace n on n.oid = c.relnamespace
  left join pg_attrdef ad on ad.adrelid = a.attrelid and ad.adnum = a.attnum
  where n.nspname = 'public' and c.relkind in ('r','v') and a.attnum > 0 and not a.attisdropped
  union all
  select 'cons', format('%s|%s|%s|%s', c.relname, co.conname, co.contype, pg_get_constraintdef(co.oid))
  from pg_constraint co join pg_class c on c.oid = co.conrelid join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public'
  union all
  select 'idx', pg_get_indexdef(i.indexrelid)
  from pg_index i join pg_class c on c.oid = i.indrelid join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public'
  union all
  select 'rls', format('%s|%s|%s', c.relname, c.relrowsecurity, c.relforcerowsecurity)
  from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r'
  union all
  select 'com', format('%s|%s', c.relname, coalesce(obj_description(c.oid, 'pg_class'), ''))
  from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind in ('r','v')
  union all
  select 'views', format('%s|%s|%s', c.relname, array_to_string(c.reloptions, ','), pg_get_viewdef(c.oid, true))
  from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'v'
  union all
  select 'fn', format('%s|%s|%s', pg_get_functiondef(p.oid), p.prosecdef, coalesce(array_to_string(p.proacl, ','), ''))
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public'
  union all
  select 'evt', format('%s|%s|%s|%s', e.evtname, e.evtevent, p.proname, array_to_string(e.evttags, ','))
  from pg_event_trigger e join pg_proc p on p.oid = e.evtfoid join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public'
  union all
  select 'pol', format('%s|%s', tablename, policyname) from pg_policies where schemaname = 'public'
  union all
  select 'seed_cfg', format('%s|%s|%s', chave, valor::text, descricao) from public.configuracao
  union all
  select 'seed_proj', format('%s|%s|%s|%s|%s|%s|%s', id, slug, nome, pai_id, descricao, estado, parametros::text) from public.projetos
)
select cat, count(*) as n, md5(string_agg(x, E'\n' order by x collate "C")) as assinatura from s group by cat order by cat;
