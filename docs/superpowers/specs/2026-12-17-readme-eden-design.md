# README do Eden e identidade inicial — desenho curto

## Intenção e porquê

Escrever o README completo do Eden (marca *seven.*) e adicionar a identidade visual inicial ao repositório.
O repositório vai ser cadastrado na FullCup (crowdfunding de projetos de IA, em homologação) para testar a
plataforma de captação. O README é a página que os apoiadores leem primeiro e, depois, a porta de entrada
de quem vai construir. O formato segue o do Agon (`Agon/bonnethead`, README já publicado).

## O produto

Um app mobile nativo e gratuito que usa IA para identificar plantas e ensinar a cuidar delas, em casa e no jardim.
Hoje a pessoa junta o cuidado pesquisando no Google, em blogs e no YouTube, e muitas vezes não consegue identificar a planta.
No Eden, a pessoa tira ou envia uma foto, a IA identifica a espécie e monta a ficha de cuidados. Cada planta ganha
lembretes (rega, adubo, poda), uma descrição pessoal e uma galeria de fotos, tudo salvo e sincronizado na nuvem.

## Objetivos

- Explicar com clareza o problema, a solução e o objetivo do Eden para os apoiadores (primeira metade).
- Descrever a arquitetura, o modelo da ficha de cuidados e o roadmap para os desenvolvedores (segunda metade).
- Mostrar a identidade visual (logo claro e escuro, ícone, paleta e tipografia).

## Não-objetivos

- Nenhum código de produto, scaffold ou dependência nesta entrega.

## Anti-objetivos

- Prometer diagnóstico garantido de doenças ou identificação 100% certa.
- Vender o Eden como rede social, marketplace de plantas ou substituto de um agrônomo ou paisagista.

## Restrições

- Stack definida pelo usuário: Flutter, MongoDB, login só com Google e Apple, app gratuito com anúncios.
- O MongoDB Atlas Device Sync foi descontinuado, então o app fala com uma API própria (mesmo motivo do Agon).
- Pl@ntNet: gratuito até 500 identificações por dia, inclusive para uso comercial; acima disso, contrato Pro.
- Plant.id (Kindwise): de €0,05 a €0,015 por identificação, conforme o volume.

## Abordagens consideradas (identificação da planta)

- **A. Só IA multimodal** (Gemini Flash): uma chamada traz a espécie e os cuidados. Custa cerca de US$ 0,003 a 0,004 por foto, mas erra mais em espécies parecidas.
- **B. API especializada (Pl@ntNet/Plant.id) para identificar e IA para os cuidados:** identifica melhor e devolve um nível de confiança, mas soma duas chamadas por foto e uma dependência paga.
- **C. Híbrido. ← escolhida pelo usuário.** A IA multimodal identifica primeiro e devolve um nível de confiança.
  Se a confiança vier abaixo do limite, a foto vai para o Pl@ntNet (dentro da cota grátis, com o Plant.id como reserva paga).
  O usuário sempre confirma a espécie antes de salvar. É o mesmo padrão do "modelo de reserva" do Agon.

## Herdado do Agon (decisão minha, por paridade)

- Produto *seven.*: backend `Seven.Eden.Api` (.NET 10 Minimal API) no monorepo Seven. Login pelo Abraham (Google/Apple via JWKS),
  IA pelo `Seven.Adapters.LLM` com teto de gasto e registro de custo, domínio no MongoDB Atlas via `Seven.Adapters.MongoDB`.
- Fotos da galeria num armazenamento de objetos (Cloudflare R2 ou similar), e não dentro do banco.
- Lembretes como **notificações locais** agendadas no aparelho (sem custo de servidor), recalculadas quando a ficha muda.
- Modelo: gratuito com anúncios discretos (nunca na tela de identificação nem nos lembretes); o anúncio com recompensa dá
  +1 identificação; o plano grátis tem limite mensal de IA; o **Eden Pro** é opcional (sem anúncios e IA ilimitada). Os dados não são vendidos.
- Quatro metas em US$ com custo estimado (mesmas premissas do Agon: lojas, construção em ~5 meses e 6 meses de operação, margem de ~15%):
  1. **Identificação + ficha de cuidados por IA** (API, login, fluxo híbrido, testes com fotos reais) — US$ 60
  2. **App MVP** (meu jardim, cadastro pela câmera/galeria, descrição pessoal, galeria de fotos, sincronização) — US$ 260
  3. **Lançamento** (lembretes, sequências de cuidado, anúncios, lojas + 3 meses no ar) — US$ 530
  4. **Eden Pro** (plano pago, diagnóstico de problemas pela foto, ajuste da rega pelo clima local + meses 4 a 6) — US$ 410
  Total ~US$ 1.260. Recompensas só não financeiras. Custo de IA por identificação publicado a cada meta.

## Estrutura do README

Igual à do Agon: logo, tagline e status → Propósito → O que é (fotografar → identificar → cuidar; tela de exemplo) → Para quem é →
O que a campanha financia (metas, custo estimado, custo de IA por identificação, recompensas) → Limites honestos → Modelo de negócio →
Roadmap → *Para desenvolvedores*: Arquitetura (mermaid + fluxo de identificação) → Ficha de cuidados (JSON) → Stack →
Estrutura do repositório → Como contribuir → Marca e licença (paleta e tipografia).

## Ativos

Recortes de `~/Downloads/Logo@2x.png` (2560×1600) em `assets/brand/`:
`eden-logo-escuro.png` (card escuro), `eden-logo-claro.png` (card creme), `eden-icone.png` (ícone verde).
`eden-tema.png` é uma cópia de `~/Downloads/Tema@2x.png`.
Paleta: Floresta `#0F1F15`, Superfície `#1A2E21`, Creme `#F5F1E6`, Tinta `#17251B`, Folha `#6CC36A`, Verde Eden `#2F7A36`,
Terra `#8B5A34`, Água `#2F74A8`. Fontes: Fraunces (títulos) e Inter (texto).

## Fica para quem escreve

- O texto final, o tom, a tela de exemplo e o JSON da ficha (que precisa cobrir luz, rega por estação, umidade, solo, adubação,
  poda, toxicidade para pets, problemas comuns e a confiança da identificação).
- Licença: "todos os direitos reservados", como no Agon.
