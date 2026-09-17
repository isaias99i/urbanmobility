import 'package:flutter/services.dart';

/// Configuracoes estaticas da TomTom para uso no app.
class TomTomConfig {
  /// Evita instanciacao da classe.
  const TomTomConfig._();

  static bool _hydrated = false;

  /// Chave da API configurada via dart-define.
  static String apiKey =
      const String.fromEnvironment('TOMTOM_API_KEY', defaultValue: 'TOMTOM_API_KEY');

  /// Base URL que pode apontar para o backend no futuro.
  static String searchBaseUrl = const String.fromEnvironment(
    'TOMTOM_SEARCH_BASE_URL',
    defaultValue: 'https://api.tomtom.com',
  );

  /// Base URL para rotas, permitindo troca futura pelo backend.
  static String routingBaseUrl = const String.fromEnvironment(
    'TOMTOM_ROUTING_BASE_URL',
    defaultValue: 'https://api.tomtom.com',
  );

  /// Linguagem padrão para as buscas.
  static String language =
      const String.fromEnvironment('TOMTOM_LANGUAGE', defaultValue: 'pt-BR');

  /// Filtro opcional de país para as buscas.
  static String countrySet =
      const String.fromEnvironment('TOMTOM_COUNTRY_SET', defaultValue: '');

  /// Carrega configuracoes nativas caso nao existam no Dart.
  static Future<void> hydrateFromNative() async {
    if (_hydrated) {
      return;
    }
    _hydrated = true;

    try {
      const channel = MethodChannel('tomtom_config');
      final result = await channel.invokeMapMethod<String, dynamic>('getConfig');
      if (result == null) {
        return;
      }

      final nativeApiKey = result['apiKey'] as String?;
      if ((nativeApiKey ?? '').isNotEmpty &&
          nativeApiKey != 'PASTE_YOUR_TOMTOM_API_KEY_HERE') {
        apiKey = nativeApiKey!;
      }

      final nativeSearch = result['searchBaseUrl'] as String?;
      if ((nativeSearch ?? '').isNotEmpty) {
        searchBaseUrl = nativeSearch!;
      }

      final nativeRouting = result['routingBaseUrl'] as String?;
      if ((nativeRouting ?? '').isNotEmpty) {
        routingBaseUrl = nativeRouting!;
      }
    } catch (_) {
      // Se falhar, mantem os valores definidos no Dart.
    }
  }
}
