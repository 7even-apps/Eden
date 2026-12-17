# Troca de mudas e parceiros locais (Meta 5): desenho curto

## Intenção e porquê

O Eden ganha duas funcionalidades, e as duas entram no README como **Meta 5** da campanha:

1. **Troca e doação de mudas e plantas entre usuários.** A pessoa anuncia uma planta ou muda dela. Quem se interessar vê o anúncio e oferece uma troca, ou pega a planta de graça se ela estiver marcada como doação. **Venda é proibida:** o Eden não permite nenhuma transação comercial entre usuários.
2. **Parceiros locais.** Hortos, lojas de material de jardinagem e serviços de jardinagem e paisagismo se cadastram, montam um perfil e fazem publicações. O usuário encontra os parceiros mais próximos. Nenhuma compra acontece dentro do app: o Eden apresenta o parceiro e a venda acontece fora. **A mensalidade dos parceiros é uma nova fonte de renda** e se soma aos anúncios e ao Eden Pro para pagar a IA.

Decisão do usuário: entrar como Meta 5 (com valor e prazo), e não em "Depois das metas".

## Objetivos

- Descrever as duas funções no README (produto, limites, modelo de negócio, roadmap, arquitetura).
- Acrescentar a Meta 5 com valor, prazo e prova de entrega, e recalcular o total.
- Reescrever o limite "Não é rede social nem loja de plantas" para algo coerente com a troca: "troca e doação, nunca venda".

## Não-objetivos

- Nenhum código de produto nesta entrega (só o README e este desenho).
- Pagamento, carrinho, frete ou intermediação entre usuários ou com parceiros.

## Anti-objetivos

- Virar marketplace: qualquer caminho de venda dentro do app, entre usuários ou com parceiros.
- Expor o endereço ou a localização exata de quem anuncia.
- Publicação de parceiro disfarçada de conteúdo do Eden.

## Abordagens consideradas

**Onde entra na campanha:**
- **Meta 5 (escolhida pelo usuário):** tem valor e prazo, e a renda dos parceiros reforça a resposta a "como um app gratuito se paga".
- Em "Depois das metas": não mexe no orçamento, mas a função fica sem dinheiro e sem data.

**Como as duas pessoas combinam a troca (decisão minha):**
- **Chat dentro do app, aberto depois que a proposta é aceita (escolhida):** ninguém precisa expor telefone, o filtro anti-venda e a denúncia valem também nas mensagens, e o chat é só texto, então sai barato.
- Mostrar o contato (WhatsApp) quando a proposta for aceita: dá menos trabalho, mas expõe o telefone e deixa a conversa fora de qualquer moderação.

**Como o parceiro paga (decisão minha):**
- **Mensalidade cobrada fora das lojas, num portal web do parceiro (escolhida):** é um serviço B2B prestado fora do app, então não passa pela compra dentro do app das lojas, e o parceiro não precisa instalar nada.
- Cobrança dentro do app: as lojas ficariam com até 30% e o cadastro do parceiro ficaria preso ao celular.

## O desenho

### Troca e doação

- **Anúncio:** criado a partir de uma planta do "Meu jardim" (já traz a espécie, a ficha e as fotos) ou de uma muda avulsa. Tem fotos, descrição, tipo (`troca` ou `doacao`) e, opcionalmente, o que a pessoa aceita em troca.
- **Busca por proximidade:** por raio e por espécie. O app mostra o bairro e a distância arredondada (por exemplo "~2 km"), nunca o endereço.
- **Proposta:** quem se interessa oferece uma ou mais plantas suas, junto com uma mensagem. Na doação, a pessoa só pede a planta. Quem anunciou aceita ou recusa.
- **Chat:** abre só depois que a proposta é aceita e serve para combinar o encontro. O app sugere encontrar em lugar público.
- **Conclusão:** os dois marcam a troca como feita. O perfil mostra quantas trocas a pessoa já concluiu.
- **Anti-venda:** anúncios e mensagens com preço, Pix ou "vendo" são barrados pelo filtro. Denúncias por venda tiram o anúncio do ar. Bloquear e denunciar está sempre a um toque.
- **A ficha acompanha o anúncio:** a toxicidade para pets aparece no anúncio. É proibido anunciar planta tirada da natureza ou espécie protegida.
- **Custo:** só texto e fotos que já existem. Nenhuma chamada nova de IA.

### Parceiros locais

- **Cadastro pelo portal web do parceiro,** com CNPJ verificado antes de entrar no ar.
- **Categorias:** horto e viveiro, loja de material de jardinagem, serviço de jardinagem e paisagismo.
- **Perfil:** endereço, horário, fotos, categorias e botões de contato (rota, WhatsApp, telefone, site).
- **Publicações:** novidades, espécies que chegaram, oficinas e promoções. Têm caráter informativo e sempre levam o selo **Parceiro**. A compra acontece na loja.
- **Para o usuário:** aba "Perto de você" (lista e mapa, filtro por categoria). Na ficha, um atalho discreto "onde encontrar substrato e adubo perto de você". Nunca aparece na identificação nem num lembrete, a mesma regra dos anúncios.
- **Planos:** *Parceiro* (perfil, publicações e presença na busca) e *Destaque* (topo da busca na região e atalho na ficha). O preço é definido no piloto. Os primeiros parceiros da cidade-piloto entram sem custo durante o teste.

### Meta 5 na campanha (decisão minha, conferível)

- **Entrega:** troca e doação com chat e moderação, portal e perfil do parceiro, a aba "Perto de você" e os meses 7 a 9 no ar.
- **Prova:** trocas concluídas e os primeiros parceiros ativos na cidade-piloto, em produção.
- **Prazo:** 6 a 8 semanas.
- **Valor:** construção de 2 meses × US$ 50 = US$ 100, mais operação de 3 meses × US$ 120 = US$ 360, mais ~15% de margem = **US$ 530**. O total passa de US$ 1.260 para **US$ 1.790**.
- **Custo estimado recalculado:** construção de ~7 meses (US$ 350), operação de 9 meses (US$ 1.080), lojas (US$ 124) e margem (US$ 236).

### Arquitetura

- **No Mongo:** novas coleções `anuncios`, `propostas`, `conversas`, `parceiros` e `publicacoes`, com índice geoespacial `2dsphere` para a busca por proximidade.
- **Portal do parceiro:** web, sobre a mesma `Seven.Eden.Api`. O login e a licença do parceiro ficam no Abraham.

## O que fica para quem for construir

- O preço dos planos de parceiro e a cidade-piloto.
- O raio padrão da busca e o arredondamento da distância.
- A lista de termos do filtro anti-venda e a fonte de espécies protegidas.
- O meio de pagamento da mensalidade no portal.
