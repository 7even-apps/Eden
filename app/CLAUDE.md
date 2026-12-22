# CLAUDE.md — app/

App Flutter do Eden (iOS e Android). Prosa, UI e mensagens em pt-BR; identificadores em inglês.

## Comandos

```bash
cp assets/env/env.example assets/env/local.env   # o asset é declarado no pubspec
flutter analyze                                   # limpo; nunca silencie com // ignore_for_file
./tool/coverage.sh --check 85                     # o gate do CI, sobre a cobertura REAL
flutter build apk --debug && flutter build ios --debug --no-codesign
```

## De onde veio a base

Do `abraham-mobile` (`seven-apps/abraham/abraham-mobile`), **copiado**, não referenciado: correção lá
não chega aqui. Vieram `api/http` (refresh single-flight no 401, `traceparent`, relato de 5xx),
`api/auth`, `core/{auth,config,bootstrap,observability,toast}`, `analysis_options.yaml` e
`tool/coverage.sh`. Ficaram de fora: login por e-mail e senha, esqueci a senha, troca de senha,
alertas de incidente (Firebase) e a migração de tokens do `SharedPreferences`.

## Sessão

- `AuthSession` (`core/auth/`) guarda os tokens só no `flutter_secure_storage`, com prefixo `eden_`.
- O login é **só** Google e Apple, pelo Emet (`/v1/emet/auth/external`). Apple só aparece no iOS.
- O refresh desloga localmente em 401/403. Falha de rede não desloga.
- `requiresPolicyReacceptance` é guardado, mas a tela de aceite dos termos ainda não existe.

## Tema

- `EdenPalette` (`theme/eden_theme.dart`) com as cores da marca (README da raiz). Widget lê cor por
  `context.palette`. Claro e escuro seguem o sistema.
- Títulos em Fraunces (`EdenTheme.display`), texto em Inter. As duas são fontes variáveis: peso por
  `FontVariation('wght', …)`.

## Armadilhas

- **Release do Android sem `android/key.properties` falha de propósito** (`checkReleaseSigning`).
  Não volte para a chave de debug.
- **`compileSdk = 37`** por causa do `flutter_secure_storage` 11.
- **`AppConfig` falha rápido** se a URL de uma API resolver para localhost num build de release.
- O URL scheme do Google no iOS vem de `ios/Flutter/Google.xcconfig` (gitignorado, opcional).
