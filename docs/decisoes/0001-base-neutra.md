# 0001 — Recomeçar de uma base neutra

**Data:** 2026-12-09 · **Estado:** aceite
**Decisão de sistema:** no Registo de decisões (Claude), linha «Base neutra». Esta nota guarda só o lado técnico.

## Contexto
O repositório e a base da Bolsa acumularam código, tabelas e agendamentos específicos antes de os fundamentos estarem fechados.

## Decisão
- Repositório: removidos o código, os testes e os workflows. Ficam `docs/decisoes/`, `supabase/` e `.devcontainer/`.
- Base da Bolsa: removidas as tabelas específicas, os 2 agendamentos e as suas funções (`supabase/migracoes/20261209_limpeza_base_neutra.sql`).

## Consequências
- O histórico do Git ainda guarda o código antigo; os dados apagados no Supabase não voltam.
- A estrutura que ficou está em `supabase/estrutura.sql` (nota 0002).
