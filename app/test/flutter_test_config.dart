import 'dart:async';

import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/in_memory_secure_store.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = InMemorySecureKeyValueStore();
  setUp(() {
    store.clear();
    AuthTokenStorage.storeForTesting = store;
  });
  tearDown(AuthTokenStorage.resetStoreForTesting);
  await testMain();
}
