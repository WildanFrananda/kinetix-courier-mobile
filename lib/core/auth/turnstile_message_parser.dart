import 'dart:convert';

sealed class TurnstileBridgeEvent {
  const TurnstileBridgeEvent();
}

class TurnstileTokenReceived extends TurnstileBridgeEvent {
  const TurnstileTokenReceived(this.token);

  final String token;
}

class TurnstileChallengeFailed extends TurnstileBridgeEvent {
  const TurnstileChallengeFailed();
}

class TurnstileBridgeIgnored extends TurnstileBridgeEvent {
  const TurnstileBridgeIgnored();
}

abstract final class TurnstileMessageParser {
  static TurnstileBridgeEvent parse(String raw) {
    final Object? decoded;

    try {
      decoded = jsonDecode(raw);
    } on Object {
      return const TurnstileChallengeFailed();
    }

    if (decoded is! Map<dynamic, dynamic>) {
      return const TurnstileChallengeFailed();
    }

    final Object? eventType = decoded['type'];
    final Object? value = decoded['value'];

    if (eventType == 'token' && value is String) {
      final String trimmed = value.trim();

      return trimmed.isEmpty
          ? const TurnstileChallengeFailed()
          : new TurnstileTokenReceived(trimmed);
    }

    if (eventType == 'error') {
      return const TurnstileChallengeFailed();
    }

    return const TurnstileBridgeIgnored();
  }

  static bool shouldAllowUrl(String rawUrl, String allowedHost) {
    if (rawUrl == 'about:blank') {
      return true;
    }

    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return false;
    }

    final String host = uri.host.toLowerCase();

    return host == 'challenges.cloudflare.com' ||
        (allowedHost.isNotEmpty && host == allowedHost);
  }

  static bool shouldAllowNavigation({
    required String rawUrl,
    required Uri challengeUri,
    required bool isMainFrame,
  }) {
    if (rawUrl == 'about:blank') {
      return true;
    }

    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return false;
    }

    if (isMainFrame) {
      return isMainChallengeHttpError(uri, challengeUri);
    }

    return shouldAllowUrl(rawUrl, challengeUri.host.toLowerCase());
  }

  static bool isMainChallengeHttpError(Uri? requestUri, Uri challengeUri) {
    if (requestUri == null) {
      return true;
    }

    return requestUri.scheme.toLowerCase() ==
            challengeUri.scheme.toLowerCase() &&
        requestUri.host.toLowerCase() == challengeUri.host.toLowerCase() &&
        requestUri.port == challengeUri.port &&
        requestUri.path == challengeUri.path;
  }
}
