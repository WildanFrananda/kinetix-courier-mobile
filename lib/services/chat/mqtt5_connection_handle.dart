import 'dart:typed_data';

abstract interface class Mqtt5ConnectionHandle {
  Future<bool> send(Uint8List packetBytes);

  Future<void> close({bool sendDisconnect = false});
}
