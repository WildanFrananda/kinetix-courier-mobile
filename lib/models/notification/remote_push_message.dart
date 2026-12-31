import 'package:flutter/foundation.dart';

@immutable
class RemotePushMessage {
  const RemotePushMessage({
    this.title,
    this.body,
    this.data = const <String, String>{},
  });

  final String? title;
  final String? body;
  final Map<String, String> data;
}
