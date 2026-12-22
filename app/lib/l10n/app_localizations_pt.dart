// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Eden';

  @override
  String get appTagline => 'Suas plantas, bem cuidadas.';

  @override
  String get loginIntro =>
      'Tire uma foto e descubra que planta é e como cuidar dela.';

  @override
  String get loginWithGoogle => 'Entrar com Google';

  @override
  String get loginWithApple => 'Entrar com Apple';

  @override
  String get loginErrorGeneric =>
      'Não foi possível entrar agora. Tente de novo.';

  @override
  String get loginGoogleNotConfigured =>
      'O login com Google ainda não foi configurado neste build.';

  @override
  String get loginTerms =>
      'Ao entrar, você concorda com os termos de uso e a política de privacidade do Eden.';

  @override
  String get homeTitle => 'Meu jardim';

  @override
  String get homeEmptyTitle => 'Seu jardim ainda está vazio';

  @override
  String get homeEmptyBody =>
      'Em breve você vai fotografar uma planta, e o Eden vai dizer que planta é e como cuidar dela.';

  @override
  String get homeMenu => 'Menu';

  @override
  String get signOut => 'Sair';
}
