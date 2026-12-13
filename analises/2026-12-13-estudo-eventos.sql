-- Testes do estudo de eventos (biotech EUA), 2026-12-13.
-- Corre-se à mão no editor SQL do Supabase (base Bolsa). Só leitura.
-- Dados: registos (fonte 'tiingo', preço ajustado), agenda (tipo 'resultados' e 'catalisador_sec'), itens (dados->>'grupo').
-- Treino: datas <= 2025-06-30. Teste: depois. Veredictos e números ficam em notas (hipóteses H1–H17, E-*, X1–X4).
-- Movimento: |retorno 10 dias| >= 20%; início = dia marcado sem outro dia marcado nos 10 anteriores.

-- 1) Catalisadores SEC por categoria (E-P, E-N, E-R, E-A, E-C, E-F)
--    reação = fecho dia+1 / fecho dia-1; deriva = dia+1 até dia+20.
set statement_timeout = '50s';
with p as materialized (
  select r.item_id, r.data, r.valor::float8 v, row_number() over (partition by r.item_id order by r.data) rn
  from registos r where r.fonte = 'tiingo'),
c as (
  select distinct on (a.item_id, a.data, substr(a.nota,5,1)) a.item_id, a.data, substr(a.nota,5,1) cat, i.dados->>'grupo' grupo
  from agenda a join itens i on i.id = a.item_id where a.tipo = 'catalisador_sec'),
e as (select c.item_id, c.data, c.cat, c.grupo, min(p.rn) rn0
  from c join p on p.item_id = c.item_id and p.data >= c.data and p.data < c.data + 7 group by 1,2,3,4),
m as (
  select e.*, pa.v/pb.v - 1 reac, p20.v/pa.v - 1 deriva,
   case when e.data <= '2025-06-30' then 'treino' else 'teste' end per
  from e join p pb on pb.item_id = e.item_id and pb.rn = e.rn0 - 1
        join p pa on pa.item_id = e.item_id and pa.rn = e.rn0 + 1
        left join p p20 on p20.item_id = e.item_id and p20.rn = e.rn0 + 20)
select cat, per, count(*) n, round(avg((reac > 0)::int)*100) pct_positiva,
  round((percentile_cont(0.5) within group (order by reac))::numeric*100, 1) mediana,
  round(avg((deriva > 0)::int)*100) pct_deriva_positiva
from m where upper(cat) <> 'C' or grupo in ('media','pequena','retirada')
group by cat, per order by cat, per desc;

-- 2) Calendário de risco (H13): dia marcado = resultados ou data FDA nos 10 dias úteis seguintes, ou vol60 >= 60%.
set statement_timeout = '58s';
with p as materialized (
  select item_id, data, rn, v/lag(v,10) over w - 1 r10, ln(v/lag(v) over w) lr from (
  select r.item_id, r.data, r.valor::float8 v, row_number() over (partition by r.item_id order by r.data) rn
  from registos r join itens i on i.id = r.item_id
  where r.fonte = 'tiingo' and i.dados->>'grupo' in ('media','pequena','retirada')) x
  window w as (partition by item_id order by rn)),
pv as materialized (select p.*,
   stddev_samp(lr) over (partition by item_id order by rn rows between 59 preceding and current row)*sqrt(252) vol60,
   bool_or(abs(r10) >= 0.2) over (partition by item_id order by rn rows between 10 preceding and 1 preceding) fa,
   lead(data,10) over (partition by item_id order by rn) d10 from p),
ev as (select item_id, rn from pv where abs(r10) >= 0.2 and coalesce(fa,false) = false),
cal as (select item_id, data, case when tipo = 'resultados' then 'R' else 'F' end k from agenda
        where tipo = 'resultados' or (tipo = 'catalisador_sec' and substr(nota,5,1) in ('A','R'))),
d as (select case when pv.data <= '2025-06-30' then 'treino' else 'teste' end per,
   exists(select 1 from cal where cal.item_id = pv.item_id and cal.data > pv.data and cal.data <= pv.d10) or pv.vol60 >= 0.6 marcado,
   exists(select 1 from ev where ev.item_id = pv.item_id and ev.rn between pv.rn+1 and pv.rn+10) fut,
   exists(select 1 from ev where ev.item_id = pv.item_id and ev.rn = pv.rn+10) alvo
  from pv where pv.rn > 60 and pv.d10 is not null)
select per, marcado, count(*) dias, round(avg(fut::int)*100,1) taxa_mov_10d, sum(alvo::int) movimentos_apanhados
from d group by 1,2 order by 1 desc,2;

-- 3) Reversão semanal (H16) e momento a 6 meses (H17): 8 piores vs 8 melhores.
set statement_timeout = '58s';
with s as (select distinct on (r.item_id, date_trunc('week', r.data)) r.item_id, date_trunc('week', r.data)::date sem, r.valor::float8 v
  from registos r where r.fonte = 'tiingo' order by r.item_id, date_trunc('week', r.data), r.data desc),
w as (select item_id, sem, v/lag(v) over (partition by item_id order by sem) - 1 r,
        lead(v) over (partition by item_id order by sem)/v - 1 rnext from s),
k as (select *, rank() over (partition by sem order by r) rb, rank() over (partition by sem order by r desc) rc,
        count(*) over (partition by sem) n from w where r is not null and rnext is not null),
sr as (select sem, avg(rnext) filter (where rb <= 8) - avg(rnext) filter (where rc <= 8) dif from k where n >= 24 group by sem)
select case when sem <= '2025-06-30' then 'treino' else 'teste' end per, count(*) semanas,
  round(avg((dif > 0)::int)*100) pct_piores_ganham from sr group by 1;
