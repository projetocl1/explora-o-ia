# Regras de trabalho — explora-o-ia

Projeto pessoal para aprender IA e criar sistemas autónomos úteis. O utilizador trabalha só num tablet Android e tem pouco conhecimento técnico.

## Como comunicar
- Responder sempre em português, linguagem simples. Explicar termos técnicos numa frase.
- Dar um exemplo do dia a dia. Respostas curtas, por passos pequenos, e dizer o próximo passo.
- Se não souber ou não tiver certeza, dizer. Testar antes de afirmar que algo é impossível.
- Ao propor automações com custo, apresentar uma estimativa de custo.

## Quem guarda o quê
- **Biblioteca do projeto (Claude Projects):** conhecimento e notas.
- **Este repositório:** código e automações. Nunca duplicar o mesmo documento nos dois sítios.

## Segurança e custos (inegociável)
- Nunca escrever chaves ou palavras-passe no código nem nos commits. Usar os secrets do GitHub (`ANTHROPIC_API_KEY`).
- Workflows novos só com gatilho manual (`workflow_dispatch`), até o utilizador autorizar execução agendada.
- Usar o modelo mais pequeno que sirva a tarefa e `max_tokens` baixo. Respeitar o teto de gasto definido na Console.
- Antes de apagar ficheiros ou alterar workflows existentes, avisar o utilizador.

## Autonomia do Claude aqui
- Pode criar e editar ficheiros e fazer commits pequenos, com mensagens claras em português.
- Alterações grandes ou que mudem custos: propor primeiro, esperar confirmação.
- Registar no fim de cada sessão o que mudou e qual é o próximo passo.

## Estrutura
- `.github/workflows/` — automações (`teste-claude.yml`, `testes.yml`; ambas só de arranque manual).
- `.devcontainer/` — ambiente Codespaces (Linux com Python).
- `A-acompanhar/`, `B-laboratorio/`, `C-cruzamento/` — código de cada vertente do projeto bolsa. Os textos vivem no projeto Claude.
- `comum/` — código partilhado. `tests/` — testes (`pytest`).
- `README.md` — visão geral e como abrir o Codespaces.
- Este repositório é **público**: nada pessoal, nenhuma chave.
