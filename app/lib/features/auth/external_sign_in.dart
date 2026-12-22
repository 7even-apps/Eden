import 'package:eden/features/auth/apple_sign_in_helper.dart' as apple;
import 'package:eden/features/auth/google_sign_in_helper.dart' as google;

abstract class ExternalSignInPort {
  Future<String?> obtainGoogleIdToken();

  Future<({String? idToken, String? displayName})> obtainAppleCredential();
}

class PlatformExternalSignIn implements ExternalSignInPort {
  const PlatformExternalSignIn();

  @override
  Future<String?> obtainGoogleIdToken() => google.obtainGoogleIdToken();

  @override
  Future<({String? idToken, String? displayName})> obtainAppleCredential() =>
      apple.obtainAppleCredential();
}

const defaultExternalSignIn = PlatformExternalSignIn();
