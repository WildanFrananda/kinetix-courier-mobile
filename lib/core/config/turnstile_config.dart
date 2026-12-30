import 'package:kinetix_courier/core/config/app_config.dart';

class TurnstileConfig {
  const TurnstileConfig({required this.baseUrl});

  const TurnstileConfig.fromEnvironment() : baseUrl = AppConfig.httpBase;

  static const String defaultChallengePath = '/api/v1/edge/turnstile/challenge';

  static final RegExp _safePathPattern = new RegExp(r'^/[A-Za-z0-9/_\-.]+$');

  final String baseUrl;

  Uri? resolveChallengeUri([String? challengePath]) {
    final String trimmedBase = baseUrl.trim();
    if (trimmedBase.isEmpty) {
      return null;
    }

    final Uri? base = Uri.tryParse(trimmedBase);
    if (base == null ||
        base.scheme.toLowerCase() != 'https' ||
        base.host.isEmpty) {
      return null;
    }

    final String trimmedPath = challengePath?.trim() ?? '';
    final String candidate = trimmedPath.isEmpty
        ? defaultChallengePath
        : trimmedPath;

    if (candidate.startsWith('//') ||
        candidate.contains('..') ||
        !_safePathPattern.hasMatch(candidate)) {
      return null;
    }

    return new Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: candidate,
    );
  }
}
