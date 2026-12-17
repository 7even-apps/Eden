# Comunidade: rede social de plantas (Meta 6), desenho curto

## Intenção e porquê

O Eden ganha uma camada social. A pessoa segue e é seguida, encontra quem seguir, publica posts com foto e reage e comenta nos posts dos outros. Também há mensagens diretas (DM). O feed passa a ser **mais um lugar para os anúncios** e, com isso, reforça a receita que paga a IA. Também dá mais visibilidade às publicações dos parceiros locais (Meta 5).

Decisões do usuário:

- Entra como **Meta 6** da campanha.
- O perfil é **público por padrão**, e a pessoa pode fechá-lo.
- A pessoa controla quatro coisas:
  - quem manda DM: qualquer pessoa, ou só quem se segue mutuamente;
  - se aceita comentários nas fotos e nas plantas dela;
  - quem comenta nos posts dela: todos, só quem a segue, ou ninguém;
  - (decorrência do perfil público) se o perfil é público ou fechado.

Isso muda um anti-objetivo do primeiro desenho (`2026-12-17-readme-eden-design.md`), que dizia "vender o Eden como rede social". A partir daqui, o Eden **é** uma rede social de plantas. O que continua valendo: o Eden não é marketplace e não substitui um agrônomo.

## Objetivos

- Descrever a comunidade e as configurações de privacidade no README.
- Acrescentar a Meta 6 com valor, prazo e prova, e recalcular o total.
- Atualizar o modelo de negócio (anúncios no feed) e a arquitetura (push, tempo real, moderação).

## Não-objetivos

- Código de produto.
- Vídeo, stories, transmissão ao vivo e grupos.
- Importar a agenda de contatos para sugerir quem seguir.

## Anti-objetivos

- Anúncio dentro de DM, de comentário ou de lembrete, ou anúncio que não esteja marcado como patrocinado.
- Expor a localização exata de alguém pelo perfil, pelos posts ou pelo jardim.
- Abrir uma porta para venda pela DM: o filtro anti-venda da Meta 5 vale para todas as mensagens.

## Abordagens consideradas

**Visibilidade padrão do perfil (decisão do usuário):**
- **Público por padrão, com opção de fechar (escolhida):** o feed ganha movimento e há mais espaço para anúncios. Em troca, a moderação precisa ser forte.
- Fechado por padrão: mais privacidade, mas o feed demora a ganhar movimento.

**Chat da troca × DM (decisão minha):**
- **Uma caixa de mensagens única (escolhida):** a conversa de troca é uma DM com o anúncio anexado. Ela sempre abre quando a proposta é aceita, qualquer que seja a configuração de DM da pessoa. Um único lugar a moderar.
- Dois sistemas separados: duplicam o código e a moderação.

**Moderação (decisão minha):**
- **Automática antes de publicar, com o `Seven.Adapters.LLM` (escolhida):** um modelo multimodal barato confere foto e texto, a denúncia leva a uma fila de revisão humana e o bloqueio é imediato. Reaproveita o teto de gasto e o registro de custo que já existem.
- Só denúncia, sem filtro prévio: mais barato, mas fica abaixo do que as lojas pedem para apps com conteúdo de usuários.

## O desenho

### Perfil e jardim público

- **Perfil:** foto, nome, @usuário, bio, posts e as plantas do jardim. Cada planta pode ser escondida do perfil.
- **O que nunca aparece:** a localização da casa e o cômodo detalhado.
- **Perfil fechado:** seguir depende de aprovação, e posts e jardim só aparecem para quem segue.

### Seguir e encontrar pessoas

- **Seguir e deixar de seguir.** No perfil fechado, o pedido de seguir depende de aprovação.
- **Sugestões de quem seguir:** pessoas da mesma cidade, pessoas que cultivam as mesmas espécies e quem segue quem você segue.
- **Busca** por nome ou @usuário.

### Posts, reações e comentários

- **Post:** fotos e texto, e opcionalmente uma planta do jardim marcada. A marcação mostra a espécie, e quem toca nela abre a ficha.
- **Reações:** poucas, com tema de planta. A primeira é a curtida (🌱).
- **Comentários:** com respostas e reação. O autor apaga qualquer comentário dos próprios posts.

### Configurações de privacidade

| Configuração | Opções | Padrão |
| --- | --- | --- |
| Perfil | Público / Fechado | Público |
| Quem pode me mandar DM | Qualquer pessoa / Só quem nos seguimos mutuamente | Só mútuos |
| Comentários nas minhas fotos e plantas | Permitir / Não permitir | Permitir |
| Quem comenta nos meus posts | Todos / Só quem me segue / Ninguém | Todos |

Os padrões de DM e de comentário são decisão minha.

### Mensagens diretas

- **Texto e foto.** Quem não pode mandar DM (segundo a configuração do destinatário) não vê o botão.
- **Conversas de troca:** aparecem na mesma caixa, com o anúncio anexado.
- **Filtro anti-venda e denúncia** valem para todas as conversas.

### Anúncios e parceiros no feed

- **Anúncios:** um a cada N posts, sempre marcado **Patrocinado**. Nunca em DM, em comentários, na identificação nem num lembrete. Quem assina o Eden Pro não vê anúncios.
- **Parceiros:** as publicações deles aparecem no feed de quem está por perto, com o selo **Parceiro**. Isso dá mais valor ao plano *Destaque*.

### Notificações

- Novo seguidor, reação, comentário e DM chegam por **push do servidor**. Isso é novo: até a Meta 5 o app só usa notificações locais.

### Meta 6 na campanha (decisão minha, conferível)

- **Entrega:**
  - perfis, seguir e sugestões;
  - posts, reações e comentários;
  - DM, configurações de privacidade, moderação e anúncios no feed;
  - meses 10 a 12 no ar.
- **Prova:** a comunidade em produção, com moderação ativa e o relatório de moderação publicado.
- **Prazo:** 6 a 8 semanas.
- **Valor:**
  - construção: 2 meses × US$ 50 = US$ 100;
  - operação: 3 meses × (US$ 120 + ~US$ 40 de moderação e feed) = US$ 480;
  - margem de ~15%: US$ 90;
  - total da Meta 6: **US$ 670**. O total da campanha passa a **US$ 2.460**.
- **Custo estimado recalculado:**
  - lojas: US$ 124;
  - construção: ~9 meses × US$ 50 = US$ 450;
  - operação: 12 × US$ 120 + 3 × US$ 40 = US$ 1.560;
  - margem: US$ 326.

### Arquitetura

- **No Mongo:** novas coleções `perfis`, `seguidores`, `posts`, `comentarios`, `reacoes` e `denuncias`. A coleção `conversas` (Meta 5) passa a guardar todas as DMs.
- **Feed:** montado na leitura (posts de quem a pessoa segue, por data, com os anúncios e os parceiros intercalados). Com esse volume, não precisa de fan-out na escrita.
- **Tempo real nas DMs:** SignalR na `Seven.Eden.Api`.
- **Push:** Firebase Cloud Messaging (FCM, que entrega também no iOS via APNs).
- **Moderação:** pelo `Seven.Adapters.LLM`, antes de publicar foto, post, comentário e mensagem.

## O que fica para quem for construir

- O conjunto exato de reações e a frequência N dos anúncios no feed.
- O modelo de moderação, os limites de rejeição e o processo da fila humana.
- Os limites contra spam: posts, comentários e DMs por hora para contas novas.
