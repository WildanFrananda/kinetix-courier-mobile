import 'dart:convert';

import 'package:injectable/injectable.dart';

@lazySingleton
class JwtExpiryExtractor {
  const JwtExpiryExtractor();

  int? extractExpiryEpochSeconds(String jwt) {
    final List<String> parts = jwt.split('.');
    if (parts.length != 3) {
      return null;
    }

    try {
      final String normalized = base64Url.normalize(parts[1]);
      final String payload = utf8.decode(base64Url.decode(normalized));
      final Object? decoded = jsonDecode(payload);
      if (decoded is! Map<dynamic, dynamic>) {
        return null;
      }

      final Object? exp = decoded['exp'];
      if (exp is int) {
        return exp;
      }
      if (exp is num) {
        return exp.toInt();
      }
      if (exp is String) {
        return int.tryParse(exp.trim());
      }

      return null;
    } on FormatException {
      return null;
    }
  }
}
