import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_config.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_handle.dart';
import 'package:kinetix_courier/services/chat/mqtt5_decoded_batch.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport_listener.dart';

part 'active_tls_mqtt5_handle.dart';

@LazySingleton(as: Mqtt5Transport)
class TlsSocketMqtt5Transport implements Mqtt5Transport {
  TlsSocketMqtt5Transport(this._packetCodec);

  final Mqtt5PacketCodec _packetCodec;

  @override
  Mqtt5ConnectionHandle connect({
    required Mqtt5ConnectionConfig config,
    required Mqtt5TransportListener listener,
  }) {
    final _ActiveTlsHandle handle = new _ActiveTlsHandle(
      config: config,
      listener: listener,
      packetCodec: _packetCodec,
    );
    unawaited(handle.start());

    return handle;
  }
}
