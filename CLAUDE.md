# Regras de trabalho — explora-o-ia

Repositório do **mundo 1 (Bolsa)**. É **público**: nada pessoal, nenhuma chave.
Estado: base neutra. Estrutura, projetos e automações ainda por definir.

> Resumo revisto a 2026-12-09. Os princípios completos vivem só no documento «Fundamentos do sistema» (Claude). Se houver diferença, vale esse.

## Como comunicar
- Português, linguagem simples. Termo técnico = explicar numa frase.
- Um exemplo do dia a dia. Passos pequenos; dizer sempre o próximo passo.
- Se não souber, dizer. Testar antes de afirmar que algo é impossível.
- Comparar cada proposta com o que os mais eficientes adotam (com fonte e grau de confiança).

## Quem guarda o quê (uma casa por tipo; as outras apontam, não copiam)
- **Supabase (base Bolsa):** dados e parâmetros. Segredos só na área de segredos do Supabase.
- **GitHub (este repositório):** código, estrutura da base, migrações e decisões técnicas.
- **Claude:** princípios no «Fundamentos do sistema»; decisões do sistema no «Registo de decisões»; conhecimento e evidência no «Ponto de referência».
- **Docs e artefactos:** vistas e relatórios; leem dos dados, não guardam a verdade.

## Segurança e custos (inegociável)
- Nunca chaves ou palavras-passe no código. Usar secrets do GitHub ou do Supabase.
- Mundos separados: numa sessão deste repositório, não abrir o repositório Pessoal nem a base do mundo 2.
- Automação nova só com arranque manual, até autorização explícita para agendar.
- Modelo mais pequeno que sirva e `max_tokens` baixo. Estimar o custo antes.
- Avisar antes de apagar ficheiros, dados ou alterar automações.

## Autonomia do Claude
- Pode criar e editar ficheiros e fazer commits pequenos, em português.
- Mudanças grandes ou com custo: propor primeiro, esperar confirmação.
- Cada mudança à base de dados: um ficheiro novo em `supabase/migracoes/` e `supabase/estrutura.sql` atualizado, no mesmo commit.
- Decisão técnica importante: nota curta em `docs/decisoes/`. Decisão do sistema: no «Registo de decisões» (Claude).

## Estrutura
- `docs/decisoes/` — uma nota por decisão técnica (contexto, escolha, consequências).
- `supabase/estrutura.sql` — a estrutura completa da base, para a recriar do zero.
- `supabase/assinatura.sql` — consulta que confirma que a base e o ficheiro coincidem.
- `supabase/migracoes/` — histórico das mudanças à base de dados.
- `supabase/funcoes/` — código das funções do Supabase (o Supabase corre, o GitHub guarda).
- `ferramentas/` — programas pequenos de recolha corridos à mão (ex.: datas da SEC).
- `analises/` — consultas SQL dos testes, para repetir os resultados (os veredictos vivem em `notas` no Supabase).
- `.devcontainer/` — ambiente Codespaces (Linux com Python).
