# Eden — app (Flutter)

O app do Eden para iOS e Android. A base (sessão, cliente HTTP com renovação de token,
configuração, login com Google e Apple) veio do `abraham-mobile`, no `seven-apps`.

| | |
| --- | --- |
| pacote Dart | `eden` |
| bundle id / applicationId | `com.seven.eden` (provisório até as contas das lojas) |
| Flutter | `.flutter-version` (3.47.6) |
| login | Emet `v1/emet/auth/external` (Google e Apple), `applicationCode` `eden-mobile` |

## Como rodar

```bash
cp assets/env/env.example assets/env/local.env   # gitignorado; preencha os client IDs
flutter pub get
flutter run
```

## Verificação

```bash
flutter analyze                   # tem de sair limpo
./tool/coverage.sh --check 85     # cobertura REAL, sem os arquivos gerados
(cd tool/comments && dart pub get && dart run bin/comments.dart --check)   # sem comentários
bash tool/check-claude-md.sh      # CLAUDE.md contra o código
flutter build apk --debug
flutter build ios --debug --no-codesign
```

## O que falta para o login funcionar num aparelho

1. **Emet:** cadastrar a aplicação `eden-mobile` (com Google e Apple habilitados).
2. **Google:** criar no Google Cloud o cliente OAuth Web (vai em `GOOGLE_CLIENT_ID`, e é o `aud` que
   o Emet confere), o cliente iOS (`GOOGLE_IOS_CLIENT_ID`) e o cliente Android com o SHA-1 da chave
   de assinatura. No iOS, copie `ios/Flutter/Google.xcconfig.example` para `ios/Flutter/Google.xcconfig`
   e preencha o client ID invertido (é o URL scheme da volta do login).
3. **Apple:** habilitar "Sign in with Apple" no App ID `com.seven.eden` (o `Runner.entitlements` já
   pede a capacidade).

Sem `GOOGLE_CLIENT_ID` o botão do Google avisa que não está configurado, e o resto do app abre normalmente.

## Release do Android

O release **não** assina com a chave de debug. Sem `android/key.properties` o build falha de propósito:

```properties
storeFile=/caminho/para/eden-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

## Ícone e fontes

- `assets/icon/eden_icon.png` (1024 px) e `eden_icon_foreground.png` (ícone adaptativo do Android)
  são o broto da marca desenhado em vetor. Depois de trocar, rode `dart run flutter_launcher_icons`.
- Fraunces e Inter estão em `assets/fonts`, sob a SIL Open Font License (`OFL-*.txt`).
