class ApiResult<T> {
  const ApiResult({
    required this.success,
    required this.statusCode,
    this.messages,
    this.data,
    this.transportError,
  });

  final bool success;
  final int statusCode;
  final List<String>? messages;
  final T? data;

  final String? transportError;

  String? get failureSummary {
    if (success) return null;
    if (transportError != null && transportError!.trim().isNotEmpty) {
      return transportError!.trim();
    }
    if (messages != null && messages!.isNotEmpty) {
      return messages!.join('\n');
    }
    return null;
  }
}

List<String> apiEmptyErrorBodyMessages(int httpStatus) {
  switch (httpStatus) {
    case 401:
    case 403:
      return [
        'HTTP $httpStatus: não autorizado (resposta vazia).',
        'O endpoint pode exigir sessão (Bearer) ou credenciais inválidas.',
      ];
    default:
      return [
        'HTTP $httpStatus: corpo vazio — não foi possível ler JSON da API.',
      ];
  }
}
