import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';

@immutable
sealed class PushNotificationTap {
  const PushNotificationTap();

  static PushNotificationTap fromPushData(Map<String, String> data) {
    final IncomingCallWakeup? wakeup = IncomingCallWakeup.fromFcmData(data);
    if (wakeup != null && wakeup.kind == CallWakeupKind.incoming) {
      return new CallWakeupNotificationTap(wakeup: wakeup);
    }

    final String? conversationId = data['conversation_id']?.trim();
    if (conversationId != null && conversationId.isNotEmpty) {
      return new ChatNotificationTap(
        conversationId: conversationId,
        orderNumber: data['order_number']?.trim().isEmpty == true
            ? null
            : data['order_number']?.trim(),
      );
    }

    final int? orderId = int.tryParse(data['order_id']?.trim() ?? '');
    final String? orderNumber = data['order_number']?.trim();
    if (orderId != null || (orderNumber != null && orderNumber.isNotEmpty)) {
      return new DispatchNotificationTap(
        orderId: orderId,
        orderNumber: orderNumber?.isEmpty == true ? null : orderNumber,
      );
    }

    return const GeneralNotificationTap();
  }
}

@immutable
class DispatchNotificationTap extends PushNotificationTap {
  const DispatchNotificationTap({this.orderId, this.orderNumber});

  final int? orderId;
  final String? orderNumber;
}

@immutable
class CallWakeupNotificationTap extends PushNotificationTap {
  const CallWakeupNotificationTap({required this.wakeup});

  final IncomingCallWakeup wakeup;
}

@immutable
class ChatNotificationTap extends PushNotificationTap {
  const ChatNotificationTap({required this.conversationId, this.orderNumber});

  final String conversationId;
  final String? orderNumber;
}

@immutable
class GeneralNotificationTap extends PushNotificationTap {
  const GeneralNotificationTap();
}
