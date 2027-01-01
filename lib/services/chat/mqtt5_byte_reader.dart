part of 'mqtt5_packet_codec.dart';

class _ByteReader {
  _ByteReader(this._bytes);

  final Uint8List _bytes;
  int _position = 0;

  int get position => _position;
  int get limit => _bytes.length;
  bool get hasRemaining => _position < limit;

  int readByte() {
    if (_position >= limit) {
      throw const FormatException('Truncated MQTT packet');
    }

    return _bytes[_position++] & 0xFF;
  }

  int readUint16() {
    final int high = readByte();
    final int low = readByte();

    return (high << 8) | low;
  }

  int readVariableByteInt() {
    int multiplier = 1;
    int value = 0;
    int count = 0;

    while (count < 4) {
      final int encodedByte = readByte();
      value += (encodedByte & 0x7F) * multiplier;
      if ((encodedByte & 0x80) == 0) {
        return value;
      }
      multiplier *= 128;
      count += 1;
    }

    throw const FormatException(
      'Malformed MQTT variable byte integer in packet body',
    );
  }

  Uint8List readBinaryData() {
    final int length = readUint16();
    if (_position + length > limit) {
      throw const FormatException('Truncated MQTT binary data');
    }

    final Uint8List slice = Uint8List.fromList(
      Uint8List.sublistView(_bytes, _position, _position + length),
    );
    _position += length;

    return slice;
  }

  String readUtf8String() => utf8.decode(readBinaryData());

  void skip(int count) {
    if (count < 0 || _position + count > limit) {
      throw const FormatException('Malformed MQTT skip length');
    }
    _position += count;
  }

  Uint8List readRemainingBytes() {
    final Uint8List slice = Uint8List.fromList(
      Uint8List.sublistView(_bytes, _position, limit),
    );
    _position = limit;

    return slice;
  }
}
