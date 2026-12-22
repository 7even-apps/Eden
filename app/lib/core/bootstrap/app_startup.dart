import 'package:eden/core/config/load_env.dart';
import 'package:flutter/widgets.dart';

Future<void> ensureAppInitialized() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppEnv();
}
