# 0001 — Recomeçar de uma base neutra

**Data:** 2026-12-09 · **Estado:** aceite

## Contexto
O sistema acumulou ativos, estratégias, subprojetos e automações antes de os fundamentos estarem fechados.

## Decisão
Limpeza definitiva de tudo o que tinha carácter individual. Ficam só:
- ferramentas e ligações (Claude, Supabase, GitHub, Docs e artefactos, conectores);
- princípios, fundamentos e o ponto de referência dos mais eficientes;
- duas bases Supabase com estrutura genérica e vazia: **Bolsa** e **A definir**.

Removido: código e workflows da bolsa neste repositório; no Supabase, tabelas de ativos, preços, notícias, eventos, hipóteses, registos de recolha e uso, os 2 agendamentos e as suas funções.

## Consequências
- Tudo o que for específico volta a ser decidido mais tarde, com mais critério.
- O histórico do Git ainda guarda o código antigo; os dados apagados no Supabase não voltam.
