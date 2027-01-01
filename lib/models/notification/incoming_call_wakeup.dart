import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/models/notification/incoming_call_wakeup.freezed.dart';

enum CallWakeupKind { incoming, cancelled }

@freezed
abstract class IncomingCallWakeup with _$IncomingCallWakeup {
  const factory IncomingCallWakeup({
    required CallWakeupKind kind,
    required String callId,
    required String conversationId,
    required String orderNumber,
    required String callerPrincipalId,
    required int expiresAtEpochMillis,
  }) = _IncomingCallWakeup;

  const IncomingCallWakeup._();

  static IncomingCallWakeup? fromFcmData(Map<String, String> data) {
    final String? rawKind = data['kind']?.trim();
    final CallWakeupKind? kind = switch (rawKind) {
      'CALL_INCOMING' => CallWakeupKind.incoming,
      'CALL_CANCELLED' => CallWakeupKind.cancelled,
      _ => null,
    };
    if (kind == null) {
      return null;
    }

    final String callId = data['call_id']?.trim() ?? '';
    final String conversationId = data['conversation_id']?.trim() ?? '';
    final String orderNumber = data['order_number']?.trim() ?? '';
    final String callerPrincipalId = data['caller_principal_id']?.trim() ?? '';
    final int? expiresAtMs = int.tryParse(data['expires_at_ms']?.trim() ?? '');

    if (callId.isEmpty ||
        conversationId.isEmpty ||
        orderNumber.isEmpty ||
        callerPrincipalId.isEmpty ||
        expiresAtMs == null ||
        expiresAtMs <= 0) {
      return null;
    }

    return new IncomingCallWakeup(
      kind: kind,
      callId: callId,
      conversationId: conversationId,
      orderNumber: orderNumber,
      callerPrincipalId: callerPrincipalId,
      expiresAtEpochMillis: expiresAtMs,
    );
  }
}
