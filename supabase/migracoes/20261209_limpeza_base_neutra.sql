-- 2026-12-09 — Limpeza para base neutra (projeto Supabase "Bolsa").
-- Já aplicada. Guardada aqui como histórico.

select cron.unschedule(jobid) from cron.job;
drop function if exists public.recolha_diaria() cascade;
drop function if exists public.verificar_recolha() cascade;
drop table if exists public.precos_diarios, public.noticias, public.eventos,
  public.hipoteses, public.recolhas_log, public.uso_servicos cascade;
drop table if exists public.ativos cascade;
delete from public.limites_servicos where servico = 'Tiingo';
delete from public.configuracao where chave in (
  'recolha.janela_dias', 'recolha.funcao', 'rotina.minutos_dia_minimo',
  'mundo.subprojetos_sugeridos', 'perfil.comunicacao', 'perfil.principios_sistema');
update public.configuracao set valor = '"Bolsa: proposito a definir."'::jsonb where chave = 'mundo.proposito';
update public.configuracao set valor = '"bolsa"'::jsonb where chave = 'sistema.projeto_raiz';
update public.projetos set slug = 'bolsa', nome = 'Bolsa',
  descricao = 'Mundo 1: Bolsa. Estrutura e subprojetos a definir.' where pai_id is null;
