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

## Acompanhamento: desenho → fatia → PR

Mesmo modelo do Agon e do Dracma. Desenho e planos vivem em `seven-apps/.claude/sdd/cross/eden-desenho/`
(decisões ED-n, `comportamento/`, `prototipo/`, `handoff.md`).

- **Experiência (protótipo do app inteiro):** https://claude.ai/artifact/LhU6SsGF8HZktsdCSnPwR5 — nenhuma fatia
  vira código antes de a tela dela estar aprovada ali.
- **Acompanhamento:** https://claude.ai/artifact/C5WBQ6bTvdiZ8vPk1Lkbfa (slug `59b57b92-df34-46b5-adb5-801995052b2d`;
  coleções `fases`, `fatias`, `decisoes`, `acoes`, `meta/geral`). Fase = meta do README; fatia = etapa do Roadmap
  (`M1.1`…); etapas `fluxo` · `plano` · `pr` · `aparelho`.
- **A cada PR fechado** (merge ou fechado sem merge), no mesmo dia: atualizar a fatia (`etapas.pr` com `Eden#n` ou
  `seven#n`, SHA do squash e link; estado da fatia e da fase), as `acoes` do dono que o PR abriu ou fechou, as
  `decisoes` novas e `meta/geral.atualizado`; e uma entrada no `handoff.md`. Teste no aparelho feito pelo dono →
  `etapas.aparelho`.

## Idioma

- Prosa, UI, mensagens de commit e docs em pt-BR; identificadores de código em inglês.

## Entrega: o fluxo da org

Segue o delivery workflow do `seven-apps/CLAUDE.md`: worktree próprio em `../Eden-worktrees/<slug>`,
branch `feat/…` ou `fix/…` da `origin/main` atualizada, PR pronto (sem `--draft`), CI verde, merge
com `gh pr merge <n> --squash --delete-branch` e limpeza no mesmo dia. Nunca commit direto na `main`.
