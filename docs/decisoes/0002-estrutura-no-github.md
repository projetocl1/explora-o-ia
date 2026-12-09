# 0002 — Estrutura da base guardada no GitHub

**Data:** 2026-12-09 · **Estado:** aceite
**Decisão de sistema:** no Registo de decisões (Claude), linha «Estrutura das bases no GitHub».

## Contexto
No plano gratuito, o Supabase pausa um projeto ao fim de cerca de uma semana com pouca atividade e não faz cópias de segurança automáticas. A história da estrutura vivia só dentro do Supabase.

## Decisão
- `supabase/estrutura.sql` guarda a estrutura completa da base Bolsa: tabelas, ligações, índices, vistas, comentários, segurança por linha e os valores iniciais da configuração.
- Não guarda dados nem segredos.
- Cada mudança futura: um ficheiro em `supabase/migracoes/` e `estrutura.sql` atualizado no mesmo commit.

## Verificação
- O ficheiro correu sem erros numa base Postgres 16 vazia.
- `supabase/assinatura.sql` deu as mesmas 10 assinaturas na base recriada e no projeto real (Postgres 17).
- Testes de comportamento, feitos na base de teste do mundo 2 (mesmas tabelas): uma tabela nova nasce com segurança por linha; um registo sem fonte é recusado; a vista do caminho dos projetos devolve a raiz.

Assinaturas de referência da Bolsa (2026-12-09):

```
cols       101  bfb8250164e2b0f072da4ca64e7709ec
com         12  3405465d4480d836a4edab831b028e9e
cons        33  5ebfa859c709f2dca4b5022339a549d0
evt          1  a7bee7f33a75f891e8d82c9134c5f4d5
fn           1  1587e589cb069edc237c18a8c39c7dad
idx         18  23fca86007a4b89ff7808a6f155a14fd
rls         10  751626f73711d410a69465d733025d44
seed_cfg     5  b8cd8934e08bcf6fb2e76be849ed7099
seed_proj    1  ab5f3909d4630953bbd3b0f87b2ba013
views        2  a194d7161ba40d68ec7932ece9b8761a
```

## Consequências
- Se a base se perder, recria-se em minutos: SQL Editor do projeto novo, colar `estrutura.sql`, correr.
- Uma pausa por falta de uso deixa de pôr a estrutura em risco. Quando houver dados, vão precisar de cópia própria.
