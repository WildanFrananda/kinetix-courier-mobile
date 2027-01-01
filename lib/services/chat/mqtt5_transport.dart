import 'package:kinetix_courier/services/chat/mqtt5_connection_config.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_handle.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport_listener.dart';

abstract interface class Mqtt5Transport {
  Mqtt5ConnectionHandle connect({
    required Mqtt5ConnectionConfig config,
    required Mqtt5TransportListener listener,
  });
}
