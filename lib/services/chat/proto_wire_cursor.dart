part of 'communication_proto_codec.dart';

class _ProtoCursor {
  _ProtoCursor(this._bytes, this._pos, this._limit);

  final Uint8List _bytes;
  int _pos;
  final int _limit;

  bool get hasRemaining => _pos < _limit;

  int? readVarint() {
    int result = 0;
    int shift = 0;

    while (shift < 64) {
      if (_pos >= _limit) {
        return null;
      }

      final int byte = _bytes[_pos++] & 0xFF;
      result |= (byte & 0x7F) << shift;
      if ((byte & 0x80) == 0) {
        return result;
      }
      shift += 7;
    }

    return null;
  }

  String? readString() {
    final int? length = readVarint();
    if (length == null || length < 0 || length > _limit - _pos) {
      return null;
    }

    try {
      final String text = utf8.decode(
        Uint8List.sublistView(_bytes, _pos, _pos + length),
      );
      _pos += length;

      return text;
    } on FormatException {
      return null;
    }
  }

  _ProtoCursor? readSubCursor() {
    final int? length = readVarint();
    if (length == null || length < 0 || length > _limit - _pos) {
      return null;
    }

    final _ProtoCursor sub = new _ProtoCursor(_bytes, _pos, _pos + length);
    _pos += length;

    return sub;
  }

  bool skipField(int wireType) {
    switch (wireType) {
      case 0:
        return readVarint() != null;
      case 1:
        return _skipBytes(8);
      case 2:
        final int? length = readVarint();
        if (length == null || length < 0 || length > _limit - _pos) {
          return false;
        }
        _pos += length;

        return true;
      case 5:
        return _skipBytes(4);
      default:
        return false;
    }
  }

  bool _skipBytes(int count) {
    if (count < 0 || _pos + count > _limit) {
      return false;
    }
    _pos += count;

    return true;
  }
}
