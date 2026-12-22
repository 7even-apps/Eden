# Eden — app de plantas da seven. (campanha + app mobile)

Repo `7even-apps/Eden`. O `README.md` é a página pública da campanha na FullCup **e** a documentação
do produto; o código do app mora em `app/`. O backend (`Seven.Eden.Api`, `Seven.Adapters.MongoDB`)
vive no monorepo `seven`, não aqui.

| pasta | o que é | detalhes em |
| --- | --- | --- |
| `README.md` | campanha, metas, custo, arquitetura, ficha de cuidados, marca | o próprio arquivo |
| `assets/brand/` | logo claro e escuro, ícone, tema (PNG) | `README.md` → "Marca e licença" |
| `docs/superpowers/specs/` | desenhos aprovados | um arquivo por desenho, com data |
| `docs/superpowers/plans/` | planos de implementação | idem |
| `app/` | app Flutter (iOS e Android) | `app/CLAUDE.md` |
| `.github/workflows/app.yml` | CI do app: format, sem comentários, guard, analyze, cobertura | `app/CLAUDE.md` → "Comandos" |

## O README é compromisso público

- Metas, valores, prazos e custos do README são o que a campanha prometeu. Mudar um número é decisão
  do dono, não ajuste de texto.
- Cada meta só conta como entregue com **commit público e nota de entrega** neste repo.
- A marca (cores, fontes, broto) é definida no README; o app segue ele (`app/lib/theme/`).

## Idioma

- Prosa, UI, mensagens de commit e docs em pt-BR; identificadores de código em inglês.

## Entrega: o fluxo da org

Segue o delivery workflow do `seven-apps/CLAUDE.md`: worktree próprio em `../Eden-worktrees/<slug>`,
branch `feat/…` ou `fix/…` da `origin/main` atualizada, PR pronto (sem `--draft`), CI verde, merge
com `gh pr merge <n> --squash --delete-branch` e limpeza no mesmo dia. Nunca commit direto na `main`.
