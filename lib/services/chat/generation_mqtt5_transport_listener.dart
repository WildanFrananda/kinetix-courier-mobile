part of 'default_chat_mqtt_client.dart';

class _GenerationTransportListener implements Mqtt5TransportListener {
  const _GenerationTransportListener({
    required this.onPacket,
    required this.onTransportClosed,
  });

  final void Function(Mqtt5Packet packet) onPacket;
  final void Function({required bool isTimeout, required bool isError})
  onTransportClosed;

  @override
  void onPacketReceived(Mqtt5Packet packet) => onPacket(packet);

  @override
  void onClosed({required bool isTimeout, required bool isError}) =>
      onTransportClosed(isTimeout: isTimeout, isError: isError);
}
