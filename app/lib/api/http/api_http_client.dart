import 'package:eden/api/http/api_http_client_stub.dart'
    if (dart.library.io) 'api_http_client_io.dart'
    as impl;
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:http/http.dart' as http;

http.Client createApiHttpClient() => impl.createApiHttpClient();

void setApiHttpClientAuthSession(AuthSession session) =>
    impl.setApiHttpClientAuthSession(session);

Future<String?> ensureFreshAccessToken() => impl.ensureFreshAccessToken();

void setApiHttpClientErrorReporter(ClientErrorReporter reporter) =>
    impl.setApiHttpClientErrorReporter(reporter);
