import '../rest_client/rest_client_exception.dart';
import 'exceptions.dart';

/// Converte uma [RestClientException] (nível de transporte) num dos
/// exceptions de domínio que os repositórios sabem apanhar
/// (AuthException/ServerException/NetworkException). Usado por todos os
/// datasources que falam com o [RestClient] directamente.
///
/// As mensagens são para o utilizador final: curtas, em português e
/// accionáveis. Nunca se propaga a "reason phrase" HTTP (ex.: "Internal
/// Server Error") nem detalhes técnicos. Quando o backend devolve uma
/// mensagem própria (validação, regra de negócio), essa é preferida.
Never mapRestException(RestClientException e) {
  final status = e.statusCode;

  // Sem resposta HTTP: sem rede, DNS, timeout, servidor inalcançável.
  // Os repositórios convertem isto em NetworkFailure ("Sem ligação...").
  if (status == null) throw const NetworkException();

  final serverMessage = _serverMessage(e.response.data);

  switch (status) {
    case 401:
      throw AuthException(
        serverMessage ??
            'Credenciais inválidas ou sessão expirada. Inicia sessão novamente.',
      );
    case 403:
      throw ServerException(
        serverMessage ?? 'Não tens permissão para fazer esta operação.',
        statusCode: 403,
      );
    case 404:
      throw ServerException(
        serverMessage ?? 'O registo pedido já não existe.',
        statusCode: 404,
      );
    case 400 || 409 || 422:
      throw ServerException(
        serverMessage ??
            'Alguns dados não são válidos. Revê e tenta novamente.',
        statusCode: status,
      );
    case 429:
      throw ServerException(
        'Demasiados pedidos seguidos. Aguarda um momento e tenta novamente.',
        statusCode: status,
      );
  }
  if (status >= 500) {
    throw ServerException(
      'O serviço está temporariamente indisponível. Tenta novamente dentro de momentos.',
      statusCode: status,
    );
  }
  throw ServerException(
    serverMessage ?? 'Não foi possível concluir a operação. Tenta novamente.',
    statusCode: status,
  );
}

/// Extrai a mensagem do corpo de erro do backend, se for legível para o
/// utilizador (texto curto, sem aspecto de stack trace).
String? _serverMessage(dynamic data) {
  if (data is! Map) return null;
  for (final key in const ['message', 'mensagem', 'error', 'detail']) {
    final value = data[key];
    if (value is String) {
      final text = value.trim();
      final looksTechnical =
          text.length > 200 ||
          text.contains('Exception') ||
          text.contains('\n    at ') ||
          text.contains('SQLSTATE');
      if (text.isNotEmpty && !looksTechnical) return text;
    }
  }
  return null;
}
