# eden app — app de plantas (Flutter)

App do Eden: fotografa a planta, a IA identifica e diz como cuidar. Hoje tem login e o jardim vazio
("Meu jardim"); o resto entra pela Meta 2 do README da raiz.

| | |
| --- | --- |
| pacote Dart | `eden` |
| bundle id | `com.seven.eden` (provisório até as contas das lojas) |
| login | Emet `v1/emet/auth/external` (Google e Apple), `applicationCode` `eden-mobile` |
| APIs | Emet (`EMET_API_URL`) · Abraham (`ABRAHAM_API_URL`) · `Seven.Eden.Api` ainda não existe |
| idioma | só `pt` (sem paridade de ARB) |
| Flutter | `.flutter-version` |

## A base é cópia, não dependência

- Veio do `abraham-mobile`: `api/http` (refresh single-flight no 401, `traceparent`, relato de 5xx),
  `api/auth`, `core/{auth,config,bootstrap,observability,toast}`, `analysis_options.yaml`,
  `tool/coverage.sh`, `tool/comments` e `tool/check-claude-md.sh`. O app do Agon é cópia deste.
- Não consome o `kairos_shared`. Correção num dos três apps **não chega aos outros**: bug na base são
  três correções (Eden, Agon, `abraham-mobile`).
- Ficou de fora: login por e-mail e senha, esqueci a senha, troca de senha, alertas de incidente
  (Firebase) e a migração de tokens do `SharedPreferences`.

## A sessão mora no keystore

- `AuthTokenStorage` grava os tokens só no `flutter_secure_storage`, com prefixo `eden_`; no iOS o
  item é `first_unlock_this_device` (não migra por backup). Backup do Android desligado.
- O login é **só** Google e Apple, pelo Emet. Apple só aparece no iOS.
- O refresh desloga localmente em 401/403; falha de rede não desloga.
- **Resposta de refresh só vale para o token que foi enviado.** Se a sessão mudou no meio (saída ou
  outra conta), o resultado é descartado — `test/api/refresh_session_race_test.dart`.
- `requiresPolicyReacceptance` é guardado, mas a tela de aceite dos termos ainda não existe.
- Testes: duplo em memória instalado para a suíte inteira em `test/flutter_test_config.dart`.

## Tema

- `EdenPalette` (`theme/eden_theme.dart`) com as cores do README da raiz, incluindo `soil` e `water`.
  Widget lê cor por `context.palette`. Claro e escuro seguem o sistema.
- Títulos em Fraunces (`EdenTheme.display`), texto em Inter. As duas são fontes variáveis: peso por
  `FontVariation('wght', …)`.
- O broto da marca é `assets/images/eden_sprout.svg`, tingido por `EdenSprout`.

## Comandos

```bash
cp assets/env/env.example assets/env/local.env   # o asset é declarado no pubspec
flutter pub get
flutter analyze          # tem de sair limpo; nunca silencie com // ignore_for_file
./tool/coverage.sh --check 85   # o gate real do CI, sobre a cobertura REAL
(cd tool/comments && dart pub get && dart run bin/comments.dart --check)   # sem comentários
bash tool/check-claude-md.sh    # este arquivo contra o código
flutter build apk --debug && flutter build ios --debug --no-codesign
```

- **Coverage:** gate de **85%** via `tool/coverage.sh` (exclui as localizações geradas).
- `dart format` só depois do `flutter pub get`: sem o `very_good_analysis` resolvido ele formata
  com o estilo errado.

## Sem comentários

- Nada de comentário — nem `//`, nem doc comment `///`, nem TODO. Intenção vai no nome; o porquê vai
  no PR, no commit ou em `docs/`.
- Só sobrevivem marcadores que uma ferramenta lê: lista `_allowed` em
  `tool/comments/lib/comments.dart` (mudar passa por review).
- Gate: `dart run bin/comments.dart --check`, no job `flutter` da CI. `--fix` remove, `--verify <ref>`
  prova que só comentário saiu.

## Armadilhas

- **Release do Android sem `android/key.properties` falha de propósito** (`checkReleaseSigning`).
  Não volte para a chave de debug.
- **`compileSdk = 37`** por causa do `flutter_secure_storage` 11.
- **`AppConfig` falha rápido** se a URL de uma API resolver para localhost num build de release.
- O URL scheme do Google no iOS vem de `ios/Flutter/Google.xcconfig` (gitignorado, opcional).
- **O repo é público: PR de fork roda sempre no `ubuntu-latest`.** O `CI_RUNNER_LINUX` da org só vale
  para push e PR do próprio repo (`runs-on` do `app.yml`), para código de terceiros nunca chegar a
  um runner self-hosted. Não simplifique para o `runs-on` dos repos privados.
- **Build de release quebra onde o debug passa.** Upgrade de Flutter, `compileSdk` ou plugin só está
  verificado depois de `flutter build apk --release`.
