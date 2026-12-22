// coverage:ignore-file — Apple Sign In SDK; exercised on iOS/macOS device builds only.
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

Future<({String? idToken, String? displayName})> obtainAppleCredential() async {
  final credential = await SignInWithApple.getAppleIDCredential(
    scopes: [
      AppleIDAuthorizationScopes.email,
      AppleIDAuthorizationScopes.fullName,
    ],
  );
  final given = credential.givenName ?? '';
  final family = credential.familyName ?? '';
  final combined = '$given $family'.trim();
  return (
    idToken: credential.identityToken,
    displayName: combined.isEmpty ? null : combined,
  );
}
