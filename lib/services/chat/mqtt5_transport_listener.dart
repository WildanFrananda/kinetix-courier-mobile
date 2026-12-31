import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';

abstract interface class Mqtt5TransportListener {
  void onPacketReceived(Mqtt5Packet packet);

  void onClosed({required bool isTimeout, required bool isError});
}
