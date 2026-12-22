import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:http/http.dart' as http;

http.Client createApiHttpClient() => http.Client();

AuthSession? _session;

void setApiHttpClientAuthSession(AuthSession session) {
  _session = session;
}

Future<String?> ensureFreshAccessToken() async => _session?.accessToken;

void setApiHttpClientErrorReporter(ClientErrorReporter reporter) {}
