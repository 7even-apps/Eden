# README do Eden — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publicar o README completo do Eden, com a identidade visual inicial, pronto para a FullCup gerar a campanha a partir dele.

**Architecture:** Só documentação: um `README.md` em português, as imagens da marca em `assets/brand/` e um diagrama mermaid que o GitHub renderiza. O formato segue o README do Agon.

**Tech Stack:** Markdown (GitHub-flavored), Mermaid, `sips` (recorte das imagens).

**Spec:** `docs/superpowers/specs/2026-12-17-readme-eden-design.md`

## Global Constraints

- Seções 2–6 com os títulos `##`: Propósito, O que é, Para quem é, O que a campanha financia, Limites honestos.
- Metas: 1. US$ 60, 2. US$ 260, 3. US$ 530, 4. US$ 410, total ~US$ 1.260.
- Recompensas apenas não financeiras.
- Nenhuma promessa de identificação 100% certa nem de diagnóstico garantido. A espécie sempre é confirmada pelo usuário.
- Pl@ntNet: grátis até 500 identificações/dia. Plant.id: €0,05 a €0,015 por identificação. Preços "consultados em dezembro de 2026".
- Licença: "todos os direitos reservados".

## Review Focus

- Links relativos quebrados (imagens, spec): todo caminho citado precisa existir.
- Mermaid inválido não renderiza no GitHub.
- O JSON da ficha precisa ser válido e cobrir: luz, rega por estação, umidade, solo, adubação, poda, toxicidade para pets, problemas comuns e confiança/origem da identificação.
- As somas das tabelas de custo precisam fechar (metas = total, linhas do custo = total).
- Os recortes do logo não podem cortar o símbolo nem o texto *seven.*.

---

### Task 1: Identidade visual no repositório

**Files:**
- Create: `assets/brand/eden-tema.png` (cópia de `~/Downloads/Tema@2x.png`)
- Create: `assets/brand/eden-logo-escuro.png`, `eden-logo-claro.png`, `eden-icone.png` (recortes de `~/Downloads/Logo@2x.png`, 2560×1600)

- [x] Recortar com `sips -c <alt> <larg> --cropOffset <y> <x>`: card escuro ≈ (49,49)–(2509,924), card creme ≈ (49,971)–(1295,1550), ícone verde ≈ (1452,1061)–(1792,1401).
- [x] Olhar cada recorte (Read da imagem): o símbolo e o texto estão inteiros e não sobra borda de outro card.
- [x] Commit: `docs: identidade visual do Eden (logo, ícone e tema)`.

### Task 2: README

**Files:**
- Modify: `README.md`

- [x] Escrever as seções da "Estrutura do README" do spec, na ordem dela.
- [x] Validar o JSON da ficha: extrair o bloco ```json e rodar `python3 -m json.tool` → sem erro.
- [x] Validar o mermaid: `npx -y @mermaid-js/mermaid-cli -i <bloco>.mmd -o <scratch>/x.svg` → gera o SVG.
- [x] Conferir os links relativos: cada `](caminho)` e `src="caminho"` local existe.
- [x] Commit: `docs: README completo do Eden`.
