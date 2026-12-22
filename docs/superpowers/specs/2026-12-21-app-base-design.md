# App Flutter: base e login (começo da Meta 2), desenho curto

## Intenção

Começar o app do Eden pelo primeiro passo da Meta 2 ("Projeto Flutter e login"): um projeto Flutter em
`app/` com a base já testada no ecossistema Seven e o login com Google e Apple funcionando em iOS e Android.

## Decisões

- **De onde veio a base (decisão do usuário):** do `abraham-mobile`, e não do app do Rio Carnaval. O
  Carnaval é projeto de cliente (LIESA) e o login dele fala com a API do Rio, com e-mail e senha. O
  `abraham-mobile` é do Seven, e o login dele já usa Google e Apple pelo Emet.
- **O que veio, copiado e não referenciado:** cliente HTTP com renovação de token no 401 (single-flight),
  `traceparent` e relato de 5xx; a sessão em `flutter_secure_storage`; `AppConfig` com proteção contra
  localhost em release; o relato de erros do cliente; os toasts; o lint estrito (`very_good_analysis`) e
  a medição de cobertura sem os arquivos gerados.
- **O que ficou de fora:** login por e-mail e senha, esqueci a senha, troca de senha, alertas de
  incidente com Firebase e a migração de tokens antigos.
- **Decisões minhas:**
  - pacote `eden`, bundle `com.seven.eden` (provisório);
  - só pt-BR;
  - tema claro e escuro seguindo o sistema, com a paleta e as fontes da marca (Fraunces e Inter
    embarcadas);
  - Apple só no iOS;
  - ícone redesenhado em 1024 px a partir do broto;
  - release do Android que falha sem `key.properties`;
  - CI no GitHub Actions com format, analyze e cobertura real mínima de 85%.

## O que existe ao fim

- Uma tela de login e a "Meu jardim" vazia, com a opção de sair.
- 105 testes e 86% de cobertura real.
- O app compila para Android e iOS.

## Pendências fora do código

- Cadastrar `eden-mobile` no Emet.
- Criar os clientes OAuth do Google (Web, iOS e Android com o SHA-1).
- Habilitar Sign in with Apple no App ID.
- Criar a chave de upload do Android.
- Criar a tela de aceite dos termos (`requiresPolicyReacceptance`).
