# Regras de trabalho — explora-o-ia

Repositório do **mundo 1 (Bolsa)**. É **público**: nada pessoal, nenhuma chave.
Estado: base neutra. Estrutura, projetos e automações ainda por definir.

## Como comunicar
- Português, linguagem simples. Termo técnico = explicar numa frase.
- Um exemplo do dia a dia. Passos pequenos; dizer sempre o próximo passo.
- Se não souber, dizer. Testar antes de afirmar que algo é impossível.
- Comparar cada proposta com o que os mais eficientes adotam (com fonte e grau de confiança).

## Quem guarda o quê (uma fonte de verdade por tipo)
- **Supabase:** dados e parâmetros.
- **GitHub:** código, migrações da base de dados e decisões técnicas.
- **Claude (projeto e docs):** conversa, princípios e conhecimento.
- **Artefactos:** vistas e relatórios; leem dos dados, não guardam a verdade.

## Segurança e custos (inegociável)
- Nunca chaves ou palavras-passe no código. Usar secrets do GitHub ou do Supabase.
- Automação nova só com arranque manual, até autorização explícita para agendar.
- Modelo mais pequeno que sirva e `max_tokens` baixo. Estimar o custo antes.
- Avisar antes de apagar ficheiros, dados ou alterar automações.

## Autonomia do Claude
- Pode criar e editar ficheiros e fazer commits pequenos, em português.
- Mudanças grandes ou com custo: propor primeiro, esperar confirmação.
- Cada mudança à base de dados fica num ficheiro em `supabase/migracoes/`.
- Cada decisão importante fica numa nota curta em `docs/decisoes/`.

## Estrutura
- `docs/decisoes/` — uma nota por decisão (contexto, escolha, consequências).
- `supabase/migracoes/` — histórico das mudanças à base de dados.
- `.devcontainer/` — ambiente Codespaces (Linux com Python).
