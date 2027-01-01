import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';

class Mqtt5DecodedBatch {
  const Mqtt5DecodedBatch({required this.packets, required this.consumedBytes});

  final List<Mqtt5Packet> packets;
  final int consumedBytes;
}
