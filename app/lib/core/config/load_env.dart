import 'package:flutter_dotenv/flutter_dotenv.dart';

const _envMergeDefaults = <String, String>{
  'ABRAHAM_API_URL': 'https://localhost:7015',
  'EMET_API_URL': 'https://localhost:7017',
  'APP_APPLICATION_CODE': 'eden-mobile',
};

Future<void> loadAppEnv({
  String localEnvAsset = 'assets/env/local.env',
  String fallbackAsset = 'assets/env/env.example',
}) async {
  await dotenv.load(fileName: fallbackAsset, mergeWith: _envMergeDefaults);

  await dotenv.load(
    fileName: localEnvAsset,
    mergeWith: Map<String, String>.from(dotenv.env),
    isOptional: true,
  );
}
