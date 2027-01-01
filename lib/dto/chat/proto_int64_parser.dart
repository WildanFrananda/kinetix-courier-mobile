abstract final class ProtoInt64Parser {
  static int? parse(Object? raw) {
    if (raw == null) {
      return null;
    }

    if (raw is int) {
      return raw;
    }

    if (raw is num) {
      return raw.toInt();
    }

    if (raw is String) {
      final String trimmed = raw.trim();

      return trimmed.isEmpty ? null : int.tryParse(trimmed);
    }

    return null;
  }
}
