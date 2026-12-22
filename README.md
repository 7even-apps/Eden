<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/eden-logo-escuro.png">
    <img src="assets/brand/eden-logo-claro.png" alt="seven. eden" width="560">
  </picture>
</p>

<h1 align="center">Eden</h1>

<p align="center">
  <strong>Suas plantas, bem cuidadas.</strong><br>
  Tire uma foto e a IA diz que planta é e como cuidar dela. Depois o app lembra a rega, o adubo e a poda de cada uma, e guarda tudo sincronizado na nuvem. Sobrou muda? Troque ou doe para alguém perto de você. E mostre o seu jardim para quem também ama plantas.
</p>

<p align="center">
  <em>Um produto <strong>seven.</strong> · App mobile gratuito · iOS e Android</em>
</p>

> **Status:** em desenvolvimento. Este README é a base da campanha do Eden na [FullCup](https://qa.fullcup.ai/).

---

## Propósito

Quem tem planta em casa aprende a cuidar dela na base da pesquisa: uma busca no Google, um blog, um vídeo no YouTube, um palpite no grupo da família. O primeiro problema vem antes do cuidado: **saber que planta é**. Sem o nome certo, cada fonte dá um conselho diferente, e a dica de rega da costela-de-adão acaba aplicada na jiboia.

E mesmo quando a pessoa acerta a espécie, o cuidado fica espalhado:

| O que a pessoa precisa saber | Onde ela procura hoje |
| --- | --- |
| **Que planta é esta?** | Comparar fotos no Google Imagens, perguntar em grupos |
| **Quanta luz e quanta água?** | Blogs que se contradizem, vídeos longos para uma resposta curta |
| **Quando regar de novo?** | A memória, ou um lembrete genérico no celular |
| **Por que a folha está amarelando?** | Fóruns, com dezenas de causas possíveis |
| **Faz mal para o gato?** | Mais uma busca, quando alguém lembra de perguntar |

O resultado é rega demais ou de menos, planta no lugar errado e a sensação de "não tenho mão para planta".

**O Eden existe para resolver isso:** uma foto basta para saber que planta é, como cuidar dela e quando fazer cada coisa.

## O que é

O Eden é um app mobile nativo e gratuito que identifica plantas com IA e acompanha o cuidado de cada uma, em três passos. Depois, ele conecta você a quem troca mudas, aos hortos e lojas de jardinagem perto de você e a uma comunidade de gente que cuida de plantas.

### 1. Fotografar

Aponte a câmera para a planta ou escolha uma foto da galeria. Folha, flor e porte ajudam, e o app orienta o enquadramento.

### 2. Identificar

A IA reconhece a espécie e monta a **ficha de cuidados do Eden**: luz, rega por estação, umidade, solo, adubação, poda, toxicidade para pets e problemas comuns. A ficha sempre traz **o nível de confiança** da identificação. Quando a IA fica em dúvida, um serviço especializado em botânica confere. Você confirma a espécie antes de salvar.

### 3. Cuidar

- **Meu jardim:** todas as suas plantas num só lugar, organizadas por cômodo ou área (sala, varanda, horta).
- **Lembretes por planta:** rega, adubo, poda e troca de vaso, com intervalos calculados a partir da ficha e ajustáveis por você.
- **Descrição pessoal:** apelido, onde está, quando chegou, de quem ganhou, o que já aconteceu com ela.
- **Galeria de fotos:** acompanhe o crescimento da sua própria planta, foto a foto.
- **Sincronizado na nuvem:** troque de celular sem perder o jardim.
- **Login simples:** só com **Google** ou **Apple**, sem senha nova para lembrar.

### Troca e doação de mudas

- **Anuncie uma planta ou muda sua:** direto do "Meu jardim", com a espécie, as fotos e a ficha já preenchidas.
- **Troca ou doação:** quem se interessar oferece uma planta em troca, ou você marca o anúncio como doação.
- **Perto de você:** busca por espécie e por distância. O app mostra o bairro e uma distância aproximada, **nunca o seu endereço**.
- **Mensagem para combinar:** a conversa abre na sua caixa de mensagens só depois que você aceita uma proposta, sem expor o seu telefone.
- **Sem venda, nunca:** o Eden não permite transação comercial entre usuários. Anúncios e mensagens com preço ou Pix são barrados.

### Hortos, lojas e jardineiros perto de você

- **Parceiros do Eden:** hortos e viveiros, lojas de material de jardinagem e serviços de jardinagem e paisagismo cadastrados na plataforma.
- **Aba "Perto de você":** lista e mapa por categoria, com horário, rota, WhatsApp, telefone e site.
- **Publicações dos parceiros:** novidades, espécies que chegaram e oficinas, sempre com o selo **Parceiro**.
- **A compra é na loja:** o Eden apresenta o parceiro, mas não vende nem intermedeia nada.

### Comunidade

- **Perfil e jardim:** seus posts e as plantas do seu jardim, com a opção de esconder qualquer planta. A localização da sua casa nunca aparece.
- **Seguir e ser seguido:** sugestões de quem seguir por cidade, pelas espécies que vocês cultivam e por quem você já segue. Também dá para buscar por nome ou @usuário.
- **Posts:** fotos e texto, e você pode marcar uma planta do jardim. Quem toca na marcação abre a ficha da espécie.
- **Reações e comentários** em posts, fotos e plantas.
- **Mensagens diretas (DM):** texto e foto, na mesma caixa das conversas de troca.

**Você decide quem participa:**

| Configuração | Opções | Padrão |
| --- | --- | --- |
| Perfil | Público ou fechado (seguir depende de aprovação) | Público |
| Quem pode me mandar DM | Qualquer pessoa ou só quem nos seguimos mutuamente | Só mútuos |
| Comentários nas minhas fotos e plantas | Permitir ou não permitir | Permitir |
| Quem comenta nos meus posts | Todos, só quem me segue, ou ninguém | Todos |

### Como a ficha fica na tela

```
┌─────────────────────────────────────────┐
│ [ foto da planta ]                      │
│ Manjericão            Ocimum basilicum  │
│ Varanda · sol pleno     confiança 96%   │
├─────────────────────────────────────────┤
│ Luz      6h de sol direto por dia       │
│ Rega     a cada 2 dias (verão)          │
│          a cada 4 dias (inverno)        │
│ Solo     úmido, nunca encharcado        │
│ Adubo    a cada 30 dias · orgânico      │
│ Poda     tire as flores para render     │
│ Pets     não tóxico                     │
├─────────────────────────────────────────┤
│ Regar hoje       [ Marcar como regada ] │
│ Próximo adubo: 4 de janeiro             │
└─────────────────────────────────────────┘
```

## Para quem é

- **Quem está começando** e quer acertar desde a primeira planta.
- **Quem já tem um jardim em casa** e perdeu a conta de quando regou cada vaso.
- **Quem herdou ou ganhou uma planta** e não faz ideia de qual é.
- **Quem tem pets ou crianças** e quer saber o que é seguro ter em casa.
- **Quem cultiva temperos e uma horta pequena** na varanda ou no quintal.
- **Quem tem mudas sobrando** e prefere trocar ou doar a jogar fora.
- **Hortos, lojas e jardineiros** que querem ser encontrados por quem cuida de plantas no bairro.
- **Quem gosta de mostrar o jardim** e de acompanhar o jardim dos outros.

## O que a campanha financia

A campanha financia **construir o Eden e manter a IA rodando** até o app se pagar com anúncios, o Eden Pro e os parceiros locais. Ela está dividida em seis metas, e cada meta só conta como entregue com **commit público e nota de entrega** neste repositório.

| Meta | Entrega | Prova | Valor |
| --- | --- | --- | --- |
| **1. Identificação + ficha de cuidados por IA** | Ficha de cuidados padrão, identificação híbrida (IA + serviço botânico), API `Seven.Eden.Api` e login Google/Apple | Um conjunto público de fotos reais de plantas domésticas identificado, com testes e a taxa de acerto publicada | US$ 60 |
| **2. App MVP** | App Flutter com meu jardim, identificação pela câmera e pela galeria, descrição pessoal, galeria de fotos e sincronização na nuvem | Build de teste (TestFlight e teste interno do Google Play) | US$ 260 |
| **3. Lançamento** | Lembretes por planta, sequências de cuidado, anúncios, publicação nas lojas + 3 primeiros meses no ar | App publicado na App Store e no Google Play | US$ 530 |
| **4. Eden Pro** | Plano pago opcional, diagnóstico de problemas pela foto, rega ajustada ao clima local + meses 4 a 6 no ar | Plano ativo nas lojas e diagnóstico em produção | US$ 410 |
| **5. Troca e parceiros** | Troca e doação de mudas com chat e moderação, portal do parceiro, aba "Perto de você" + meses 7 a 9 no ar | Trocas concluídas e primeiros parceiros ativos na cidade-piloto | US$ 530 |
| **6. Comunidade** | Perfis, seguir, posts, reações, comentários, DM, configurações de privacidade, moderação e anúncios no feed + meses 10 a 12 no ar | Comunidade em produção, com relatório de moderação publicado | US$ 670 |
| | | **Total** | **US$ 2.460** |

**Para onde vai o dinheiro, em ordem de prioridade:**

1. **Uso de IA:** no desenvolvimento e em cada identificação.
2. **Infraestrutura:** MongoDB Atlas, hospedagem da API e armazenamento das fotos.
3. **Contas de desenvolvedor:** Apple Developer Program e Google Play Console.
4. **Lançamento:** página do app, material para as lojas e primeiros testes com usuários.

### Custo estimado

A meta total cobre a construção (~9 meses) e os **12 primeiros meses com o app no ar**. O valor não inclui as horas de desenvolvimento nem a marca.

| Item | Como foi calculado | Valor |
| --- | --- | --- |
| Lojas | Apple Developer US$ 99/ano + Google Play US$ 25 (uma vez) | US$ 124 |
| Construção | ~9 meses × (infra ~US$ 30 + IA de testes ~US$ 20) | US$ 450 |
| Operação | 12 meses × (infra e fotos ~US$ 60 + IA ~US$ 60 para ~2 mil usuários ativos) + 3 meses × ~US$ 40 de moderação e feed | US$ 1.560 |
| Margem | ~15%, arredondada por meta | US$ 326 |
| **Total** | | **~US$ 2.460** |

Cada meta recebe a sua parte: as lojas entram na Meta 2 (o TestFlight exige a conta Apple), e a operação se divide entre as Metas 3 a 6. A comunidade acrescenta a moderação automática de fotos e textos, e a troca não usa IA: são textos e fotos, então custa pouco além da infraestrutura.

**Quanto custa a IA por identificação.** Uma foto com o pedido gasta cerca de 2 mil tokens de entrada, e a ficha de cuidados, cerca de 1,5 mil de saída.

| Serviço | Preço | Por identificação |
| --- | --- | --- |
| Gemini 3.1 Flash-Lite | US$ 0,25 / 1,50 por 1M tokens (entrada / saída) | ~US$ 0,003 |
| Gemini 2.5 Flash | US$ 0,30 / 2,50 por 1M tokens (entrada / saída) | ~US$ 0,004 |
| Pl@ntNet (conferência quando a IA tem dúvida) | Grátis até 500 identificações por dia, inclusive uso comercial | US$ 0 |
| Plant.id (reserva paga, só se a cota do Pl@ntNet acabar) | €0,05 a €0,015 por identificação, conforme o volume | ~US$ 0,02 a 0,05 |

A conta usa **~US$ 0,015 por operação de IA**, já contando novas tentativas, a reserva paga e o diagnóstico do Eden Pro.

**Como o custo cresce**, supondo 2 operações de IA por usuário ativo por mês:

| Usuários ativos/mês | IA | Infra e fotos | Total/mês |
| --- | --- | --- | --- |
| 500 | ~US$ 15 | ~US$ 20 a 40 | ~US$ 35 a 55 |
| 2.000 | ~US$ 60 | ~US$ 45 a 60 | ~US$ 105 a 120 |
| 10.000 | ~US$ 300 | ~US$ 100 a 140 | ~US$ 400 a 440 |

Acima de ~2 mil usuários, quem paga a IA são os anúncios, o limite mensal do plano grátis, o Eden Pro, a mensalidade dos parceiros locais e os anúncios no feed da comunidade. Um **teto de gasto mensal** no backend corta as chamadas de IA se o mês sair do previsto, então a conta nunca foge do controle.

> Preços consultados em dezembro de 2026 e sujeitos a mudança. A campanha vai publicar o custo real ao fim de cada meta.

**Transparência de custo:** cada chamada de IA já é registrada com modelo, tokens e custo pelo adapter de IA do Seven. O Eden vai publicar **o custo médio de IA por identificação**, atualizado a cada meta. É a resposta direta a "como um app gratuito paga a IA?".

**Recompensas (não financeiras):**

- **Testador antecipado:** acesso às builds de teste antes do lançamento.
- **Créditos:** seu nome na tela "Quem apoiou o Eden".
- **Voz no roadmap:** voto nas próximas funcionalidades depois da Meta 6.

## Limites honestos

- **A IA pode errar a espécie.** Plantas jovens, sem flor ou parecidas entre si confundem qualquer modelo. Por isso a ficha mostra **a confiança da identificação**, a dúvida vai para um serviço botânico especializado e **nada é salvo sem a sua confirmação**.
- **A ficha é um ponto de partida, não uma receita exata.** Luz, clima, vaso e substrato mudam a necessidade de cada planta. Os intervalos de rega são sugestões que você ajusta, e o app guarda o seu ajuste.
- **O diagnóstico de problemas não substitui um agrônomo.** Ele aponta causas prováveis para folhas amarelas, manchas ou pragas e sugere o que tentar. Em casos graves, de lavoura ou de plantas valiosas, procure um profissional.
- **A toxicidade para pets é informativa.** Ela vem de bases públicas e da ficha da espécie. Se o seu animal comeu uma planta, procure um veterinário.
- **Os lembretes dependem do celular.** Eles são notificações locais e precisam da sua permissão. Se o sistema economizar bateria demais, um aviso pode atrasar.
- **O plano gratuito tem limite mensal de IA.** É ele que mantém o app gratuito. O limite é generoso, e anúncios com recompensa liberam identificações extras.
- **Troca e doação, nunca venda.** O Eden não é loja de plantas nem marketplace. Não há pagamento entre usuários no app, e anúncios com preço são removidos.
- **O encontro da troca é por sua conta.** O Eden esconde o seu endereço, sugere lugar público e permite bloquear e denunciar, mas não confere a planta nem a pessoa do outro lado.
- **Planta da natureza não entra.** É proibido anunciar planta tirada da mata ou espécie protegida. A toxicidade da ficha aparece no anúncio.
- **A moderação pode falhar.** Fotos, posts, comentários e mensagens passam por um filtro automático antes de publicar, e as denúncias vão para revisão humana. Mesmo assim, algo pode passar. Por isso bloquear e denunciar estão sempre a um toque.
- **O perfil é público por padrão.** Qualquer pessoa vê os seus posts e as plantas que você não esconder. Se preferir, feche o perfil nas configurações.
- **Parceiro não é garantia.** O Eden verifica o CNPJ antes do cadastro, mas o produto e o serviço são do parceiro, e a compra acontece fora do app.

## Modelo de negócio

O Eden é **gratuito de verdade**: meu jardim, fichas, lembretes, descrição, galeria de fotos e sincronização não custam nada.

| | Grátis | Eden Pro (opcional) |
| --- | --- | --- |
| Meu jardim, fichas, lembretes, galeria, sincronização | ✓ | ✓ |
| Identificações por IA | Limite mensal + extras por anúncio com recompensa | Ilimitadas |
| Diagnóstico de problemas pela foto | — | ✓ |
| Rega ajustada ao clima local | — | ✓ |
| Troca e doação de mudas | ✓ | ✓ |
| Hortos, lojas e jardineiros perto de você | ✓ | ✓ |
| Comunidade: seguir, posts, comentários e DM | ✓ | ✓ |
| Anúncios | Discretos, nunca na identificação nem nos lembretes | Sem anúncios |

- **Anúncios discretos:** aparecem em pontos neutros (lista do jardim, depois de salvar uma planta) e **no feed da comunidade, um a cada tantos posts, sempre marcados como Patrocinado**. Nunca aparecem durante a identificação, num lembrete, numa DM nem nos comentários.
- **Anúncio com recompensa:** "assista e ganhe +1 identificação por IA".
- **Eden Pro:** assinatura opcional pelas lojas, usando o licenciamento que o ecossistema Seven já tem.
- **Parceiros locais:** hortos, lojas e serviços de jardinagem pagam uma mensalidade, cobrada fora do app num portal web, para ter perfil, publicações e presença na busca. O plano *Destaque* coloca o parceiro no topo da busca da região e num atalho discreto da ficha ("onde encontrar substrato perto de você"), nunca na identificação nem num lembrete. As publicações dos parceiros também aparecem no feed de quem está por perto, com o selo **Parceiro**. Os primeiros parceiros da cidade-piloto não pagam durante o teste.
- **Sem comissão sobre venda:** o Eden não intermedeia nenhuma compra, nem entre usuários nem com parceiros.
- **Seus dados não são vendidos.** As fotos e os dados do seu jardim servem só para o app funcionar para você.

## Roadmap

As durações contam a partir da abertura da campanha, em sequência. As datas no calendário dependem de quando ela abrir e de como as metas forem financiadas. Login, IA e licenciamento já existem no ecossistema Seven, e é por isso que a primeira meta é curta.

As metas são entregues **nesta ordem, uma depois da outra**, porque cada uma usa o que a anterior entregou:

```mermaid
flowchart LR
  M1["1. Identificação + ficha<br/>3–4 semanas"] --> M2["2. App MVP<br/>4–6 semanas"]
  M2 --> M3["3. Lançamento<br/>6–8 semanas"]
  M3 --> M4["4. Eden Pro<br/>4–6 semanas"]
  M4 --> M5["5. Troca e parceiros<br/>6–8 semanas"]
  M5 --> M6["6. Comunidade<br/>6–8 semanas"]
```

- **1 → 2:** o app só existe em cima da API, da ficha e do login da Meta 1.
- **2 → 3:** lembretes, anúncios e a publicação nas lojas precisam do app pronto.
- **3 → 4:** o Eden Pro é vendido pelas lojas, então o app precisa estar publicado.
- **4 → 5:** a troca parte das plantas do "Meu jardim" já em uso, e a receita dos parceiros entra quando a base de usuários já existe.
- **5 → 6:** a DM da comunidade nasce do chat da troca, e o feed reaproveita os anúncios e as publicações dos parceiros.

A coluna **Entrega prevista** soma as durações: o primeiro número é o cenário mais rápido, o segundo o mais lento.

| Ordem | Meta | Etapas de construção | Duração | Entrega prevista |
| --- | --- | --- | --- | --- |
| 1º | **1. Identificação + ficha** | Esquema da ficha de cuidados e conjunto de fotos de teste → `Seven.Eden.Api` + adapter MongoDB → identificação pela IA → conferência pelo Pl@ntNet → taxa de acerto publicada | 3–4 semanas | semana 3 a 4 |
| 2º | **2. App MVP** | Projeto Flutter e login → identificação com câmera e galeria → meu jardim e ficha → descrição e galeria de fotos → sincronização | 4–6 semanas | semana 7 a 10 |
| 3º | **3. Lançamento** | Lembretes por planta → sequências de cuidado → anúncios → testes com apoiadores → revisão das lojas | 6–8 semanas | semana 13 a 18 |
| 4º | **4. Eden Pro** | Assinatura nas lojas → diagnóstico de problemas pela foto → rega ajustada ao clima local | 4–6 semanas | semana 17 a 24 |
| 5º | **5. Troca e parceiros** | Anúncios e busca por proximidade → propostas e chat → filtro anti-venda e denúncia → portal e perfil do parceiro → aba "Perto de você" → piloto numa cidade | 6–8 semanas | semana 23 a 32 |
| 6º | **6. Comunidade** | Perfis e seguir → posts, reações e comentários → DM (unindo o chat da troca) → configurações de privacidade → moderação e push → anúncios no feed | 6–8 semanas | semana 29 a 40 |
| | | | **Total** | **~7 a 9 meses** (29 a 40 semanas) |

As Metas 3, 5 e 6 são as mais longas. A 3 depende de terceiros: a revisão da App Store e as permissões de notificação e de câmera costumam pedir ajustes. A 5 e a 6 lidam com conteúdo de outras pessoas, e a moderação e a privacidade pedem mais teste.

**Depois das metas:** compartilhar o jardim com a família (quem regou hoje?), widget de "regar hoje" na tela inicial, calendário de plantio para a horta e modo offline completo.

---

# Para desenvolvedores

## Arquitetura

O Eden é um produto do ecossistema **seven.** e reaproveita o que já existe e já está testado lá: identidade, licenciamento e o adapter de IA. O domínio próprio do Eden (plantas, fichas e histórico de cuidado) vive no **MongoDB Atlas**, porque uma ficha de cuidados é naturalmente um documento: cada espécie traz campos diferentes. As fotos ficam num armazenamento de objetos, e o banco guarda só a referência.

```mermaid
flowchart LR
  subgraph Device["Celular"]
    App["App Flutter Eden"]
    Camera["Câmera e galeria"]
    Notif["Notificações locais"]
    Ads["SDK de anúncios"]
  end

  App --> Camera
  App -- "agenda lembretes" --> Notif
  App --> Ads
  App -- "login Google / Apple" --> Emet["Emet<br/>login do Seven"]
  App -- "perfil e licença" --> Abraham["Abraham API<br/>identidade e licenças"]
  App -- "HTTPS + JWT" --> EdenApi["Seven.Eden.Api<br/>.NET 10 Minimal API"]

  EdenApi -- "valida sessão e plano" --> Abraham
  EdenApi --> Mongo[("MongoDB Atlas<br/>plantas, fichas, cuidados")]
  EdenApi --> Fotos[("Armazenamento de objetos<br/>galeria de fotos")]
  EdenApi --> LLM["Seven.Adapters.LLM<br/>teto de gasto e registro de uso"]
  LLM --> Providers["Provedores de IA"]
  EdenApi -- "confiança baixa" --> Botanica["Pl@ntNet / Plant.id"]
  Portal["Portal web do parceiro"] -- "HTTPS + JWT" --> EdenApi
  Portal -- "login e licença do parceiro" --> Abraham
  EdenApi -- "seguidores, comentários, DM" --> Push["Firebase Cloud Messaging<br/>push no Android e iOS"]
  Push --> App
  EdenApi -- "moderação de fotos e textos" --> LLM
```

| Peça | O que faz | Origem |
| --- | --- | --- |
| **App Flutter** | Interface, câmera, meu jardim, galeria, lembretes como notificações locais, anúncios | Este repositório, seguindo as convenções dos apps Flutter do Seven (`kairos-shared`) |
| **Seven.Eden.Api** | Endpoints do Eden: identificação, fichas, plantas, fotos, histórico de cuidado, anúncios de troca, propostas, parceiros, comunidade (perfis, feed, comentários, reações) e DM em tempo real (SignalR) | Novo host no monorepo Seven |
| **Portal do parceiro** | Cadastro, perfil, publicações e mensalidade de hortos, lojas e serviços (Meta 5) | Novo app web |
| **Emet** | Login Google/Apple (validação do token do provedor), refresh e sessões | Existente no Seven |
| **Abraham** | Contas, licenças (Eden Pro e planos de parceiro) e telemetria de erros do app | Existente no Seven |
| **Seven.Adapters.LLM** | Chamadas de IA em 5 provedores, roteamento por propósito, teto de gasto e registro de custo | Existente no Seven |
| **Seven.Adapters.MongoDB** | Persistência do domínio Eden | Novo adapter no Seven |
| **Firebase Cloud Messaging** | Push de novos seguidores, reações, comentários e DMs (Meta 6) | Serviço externo |
| **Pl@ntNet / Plant.id** | Conferência botânica quando a IA tem pouca confiança | Serviços externos |
| **Armazenamento de objetos** | Fotos da galeria, com URLs assinadas (Cloudflare R2 ou similar) | Serviço gerenciado |

**Por que uma API, e não o app falando direto com o banco:** o Atlas Device Sync (Realm) foi descontinuado. Além disso, as chaves de IA e do serviço botânico e o teto de gasto precisam ficar no servidor, nunca no celular.

**Por que dois tipos de notificação:** os lembretes de cuidado continuam locais. O push do servidor só entra na Meta 6, para o que vem de outras pessoas (seguidores, comentários e DMs).

**Por que lembretes locais:** os intervalos saem da ficha, e o próprio aparelho agenda as notificações. Isso não custa nada no servidor e funciona sem internet. Quando a ficha ou um intervalo muda, o app reagenda.

### Fluxo de identificação

1. O app reduz a foto e a envia para `Seven.Eden.Api`.
2. A API confere o plano do usuário e o limite mensal de IA.
3. Um modelo multimodal identifica a espécie e preenche a **ficha de cuidados**, sempre no mesmo esquema e com saída estruturada, incluindo um nível de confiança.
4. Se a confiança vier abaixo do limite, a foto vai para o **Pl@ntNet**, dentro da cota grátis, ou para o **Plant.id** se a cota acabar. O resultado botânico corrige a espécie, e a IA refaz a ficha para ela.
5. A ficha passa por validação de esquema, e o que não for válido volta marcado para revisão.
6. O app mostra a espécie, a confiança e até duas alternativas. O usuário confirma, e a planta entra no jardim com os lembretes agendados.

### Troca e parceiros

- **Coleções novas no MongoDB:** `anuncios`, `propostas`, `conversas`, `parceiros` e `publicacoes`. Anúncios e parceiros guardam um ponto geográfico com índice `2dsphere`, e a API devolve só o bairro e a distância arredondada.
- **Anúncio:** `tipo` é `troca` ou `doacao`. O `status` segue `ativo` → `reservado` → `concluido` (ou `removido`).
- **Proposta:** lista as plantas oferecidas e uma mensagem. O chat só existe depois que a proposta é `aceita`.
- **Filtro anti-venda:** roda na API, em anúncios e mensagens, antes de gravar. As denúncias vão para uma fila de moderação.

### Comunidade

- **Coleções novas no MongoDB:** `perfis`, `seguidores`, `posts`, `comentarios`, `reacoes` e `denuncias`. A coleção `conversas` da Meta 5 passa a guardar todas as DMs, e as conversas de troca levam o anúncio anexado.
- **Feed montado na leitura:** os posts de quem a pessoa segue, por data, com os anúncios e as publicações de parceiros intercalados. Com esse volume, não precisa de fan-out na escrita.
- **Privacidade aplicada na API:** perfil `publico` ou `fechado`, DM `todos` ou `mutuos`, comentários em fotos e plantas `sim` ou `nao`, e comentários em posts `todos`, `seguidores` ou `ninguem`. O app só esconde os botões, mas quem decide é a API.
- **Moderação antes de publicar:** foto, post, comentário e mensagem passam por um modelo multimodal barato no `Seven.Adapters.LLM`, com o mesmo teto de gasto. O que é rejeitado volta com o motivo, e as denúncias vão para revisão humana.

## Ficha de cuidados

A ficha é o coração do Eden: **toda** identificação, de qualquer planta, vira este formato. A planta do usuário guarda a ficha da espécie e, ao lado, os dados pessoais dele: apelido, cômodo, descrição, fotos e lembretes.

```json
{
  "planta": {
    "apelido": "Manjericão da varanda",
    "comodo": "Varanda",
    "descricao": "Muda comprada na feira. Rende melhor quando tiro as flores.",
    "adicionadaEm": "2026-12-17",
    "fotos": [
      { "url": "fotos/u1/p1/2026-12-17.jpg", "tiradaEm": "2026-12-17", "capa": true }
    ],
    "lembretes": [
      { "tipo": "rega", "intervaloDias": 2, "proximo": "2026-12-19", "ajustadoPeloUsuario": false },
      { "tipo": "adubo", "intervaloDias": 30, "proximo": "2027-01-04", "ajustadoPeloUsuario": true }
    ]
  },
  "ficha": {
    "identificacao": {
      "nomeCientifico": "Ocimum basilicum",
      "nomesPopulares": ["Manjericão", "Alfavaca"],
      "familia": "Lamiaceae",
      "confianca": 0.96,
      "origem": "ia",
      "alternativas": [
        { "nomeCientifico": "Ocimum tenuiflorum", "confianca": 0.02 }
      ],
      "confirmadaPeloUsuario": true
    },
    "luz": { "tipo": "sol-pleno", "horasSolDireto": { "min": 6, "max": 8 } },
    "rega": {
      "porEstacao": {
        "verao": { "intervaloDias": 2 },
        "inverno": { "intervaloDias": 4 }
      },
      "sinal": "Regue quando o primeiro centímetro de terra estiver seco."
    },
    "umidade": "media",
    "temperaturaC": { "min": 15, "max": 30 },
    "solo": { "tipo": "rico em matéria orgânica", "drenagem": "boa", "ph": { "min": 6.0, "max": 7.5 } },
    "adubacao": { "intervaloDias": 30, "tipo": "orgânico", "epoca": "primavera e verão" },
    "poda": { "quando": "Sempre que surgirem flores", "como": "Corte as pontas acima de um par de folhas." },
    "toxicidade": { "caes": false, "gatos": false, "humanos": false },
    "problemasComuns": [
      { "sintoma": "Folhas amarelas embaixo", "causaProvavel": "Excesso de água", "oQueFazer": "Espace a rega e confira a drenagem." },
      { "sintoma": "Caule fino e comprido", "causaProvavel": "Pouca luz", "oQueFazer": "Leve para um lugar com mais sol direto." }
    ]
  }
}
```

**Origem da identificação:** `ia`, `plantnet`, `plantid` ou `usuario` (quando a pessoa corrige a espécie).
**Luz:** `sol-pleno`, `meia-sombra`, `sombra` ou `luz-indireta`.
**Umidade:** `baixa`, `media` ou `alta`.
**Lembretes:** `rega`, `adubo`, `poda` e `troca-de-vaso`, com o intervalo da ficha como padrão e o ajuste do usuário preservado.

## Stack

| Camada | Tecnologia |
| --- | --- |
| App | Flutter (iOS e Android) |
| Login | Google Sign-In e Sign in with Apple, validados no Emet (login do Seven) |
| API | .NET 10 Minimal API (`Seven.Eden.Api`), arquitetura hexagonal do Seven (`Domain` ← `Application` ← `Adapters` ← `Api`) |
| Banco | MongoDB Atlas |
| Fotos | Armazenamento de objetos compatível com S3 (Cloudflare R2 ou similar) |
| IA | `Seven.Adapters.LLM` (Anthropic, Gemini, Vertex AI, OpenAI, Azure OpenAI), com teto de gasto |
| Botânica | Pl@ntNet API (cota grátis) e Plant.id (reserva paga) |
| Lembretes | Notificações locais agendadas no aparelho |
| Push e tempo real | Firebase Cloud Messaging (Android e iOS) e SignalR para as DMs |
| Monetização | SDK de anúncios no app, assinatura Eden Pro pelas lojas e mensalidade de parceiros pelo portal web |

## Estrutura do repositório

```
.
├── README.md                  # este arquivo
├── assets/
│   └── brand/                 # logo, ícone e tema do app
├── docs/
│   └── superpowers/
│       ├── specs/             # desenhos aprovados
│       └── plans/             # planos de implementação
└── app/                       # app Flutter: base e login prontos (ver app/README.md)
```

O backend (`Seven.Eden.Api` e `Seven.Adapters.MongoDB`) vive no monorepo **seven**, junto com o Abraham e o adapter de IA que ele reaproveita.

## Como contribuir

O projeto está no começo. Por enquanto, a melhor contribuição é **mandar fotos reais das suas plantas** com o nome certo, quando você souber: elas viram casos de teste da identificação, e as que confundem a IA são as mais valiosas. Abra uma issue com a foto anexada, sem pessoas nem dados pessoais na imagem.

Os desenhos ficam em [`docs/superpowers/specs/`](docs/superpowers/specs/), e cada meta da campanha é entregue com um commit público e uma nota de entrega.

## Marca e licença

<p>
  <img src="assets/brand/eden-icone.png" alt="Ícone do app Eden" width="120">
</p>

- **Marca:** *seven. eden*, com o broto como símbolo e o nome em tipografia serifada.
- **Arquivos:** [`assets/brand/eden-logo-escuro.png`](assets/brand/eden-logo-escuro.png) (logo sobre fundo escuro), [`assets/brand/eden-logo-claro.png`](assets/brand/eden-logo-claro.png) (logo sobre fundo creme) e [`assets/brand/eden-icone.png`](assets/brand/eden-icone.png) (ícone do app: broto creme sobre o verde).
- **Tema:** [`assets/brand/eden-tema.png`](assets/brand/eden-tema.png) (paleta e tipografia, abaixo).

### Paleta e tipografia

<p align="center">
  <img src="assets/brand/eden-tema.png" alt="Paleta e tipografia do Eden" width="720">
</p>

| Cor | Hex | Uso |
| --- | --- | --- |
| Floresta | `#0F1F15` | Fundo escuro |
| Superfície | `#1A2E21` | Cards no escuro |
| Creme | `#F5F1E6` | Fundo claro |
| Tinta | `#17251B` | Texto |
| Folha | `#6CC36A` | Destaque no modo escuro |
| Verde Eden | `#2F7A36` | Cor primária, botões |
| Terra | `#8B5A34` | Adubo, solo |
| Água | `#2F74A8` | Rega |

| Fonte | Uso |
| --- | --- |
| [**Fraunces**](https://fonts.google.com/specimen/Fraunces) | Títulos e nomes das plantas |
| [**Inter**](https://fonts.google.com/specimen/Inter) | Texto e interface, legível em telas pequenas e com números claros para horários de rega e medidas |

As duas fontes são gratuitas no Google Fonts, sob a SIL Open Font License.

### Licença

- **Código e documentação:** © seven. Todos os direitos reservados, até a decisão sobre abrir o código.
