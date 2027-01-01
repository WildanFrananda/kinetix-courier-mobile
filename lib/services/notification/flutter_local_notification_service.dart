import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:clock/clock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';
import 'package:kinetix_courier/models/notification/push_notification_tap.dart';
import 'package:kinetix_courier/services/notification/local_notification_service.dart';
import 'package:kinetix_courier/services/notification/notification_channel_ids.dart';

@LazySingleton(as: LocalNotificationService)
class FlutterLocalNotificationService implements LocalNotificationService {
  FlutterLocalNotificationService();

  static const Color _accentColor = Color(0xFFC2410C);
  static const String _smallIcon = 'ic_kinetix_notification';
  static const int _callNotificationBaseId = 50000;

  final FlutterLocalNotificationsPlugin _plugin =
      new FlutterLocalNotificationsPlugin();
  final StreamController<PushNotificationTap> _taps =
      new StreamController<PushNotificationTap>.broadcast();

  bool _initialized = false;
  int _nextId = 1000;

  @override
  Stream<PushNotificationTap> get taps => _taps.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        await android.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannelIds.dispatch,
            'Dispatch & order alerts',
            description:
                'New delivery assignments, route updates, and proof reminders.',
            importance: Importance.high,
          ),
        );
        await android.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannelIds.calls,
            'Incoming voice calls',
            description:
                'High-priority voice call alerts from buyers and merchants on active orders.',
            importance: Importance.max,
          ),
        );
        await android.createNotificationChannel(
          const AndroidNotificationChannel(
            NotificationChannelIds.general,
            'General updates',
            description: 'Account, verification, and operational notices.',
            importance: Importance.defaultImportance,
          ),
        );
      }

      final NotificationAppLaunchDetails? launchDetails = await _plugin
          .getNotificationAppLaunchDetails();
      final NotificationResponse? response =
          launchDetails?.notificationResponse;
      if (launchDetails?.didNotificationLaunchApp == true && response != null) {
        _onNotificationResponse(response);
      }

      _initialized = true;
    } on Object catch (e) {
      AppLogger.debug('local notification setup skipped: $e');
    }
  }

  @override
  Future<void> showDispatchOrGeneral({
    required String title,
    required String body,
    required Map<String, String> data,
  }) async {
    await initialize();
    final bool isDispatch =
        (data['order_id']?.trim().isNotEmpty ?? false) ||
        (data['order_number']?.trim().isNotEmpty ?? false) ||
        data['template'] == 'COURIER_ASSIGNED' ||
        data['template'] == 'COURIER_OFFER';

    final String channelId = isDispatch
        ? NotificationChannelIds.dispatch
        : NotificationChannelIds.general;
    final String channelName = isDispatch
        ? 'Dispatch & order alerts'
        : 'General updates';

    final NotificationDetails details = new NotificationDetails(
      android: new AndroidNotificationDetails(
        channelId,
        channelName,
        icon: _smallIcon,
        color: _accentColor,
        importance: isDispatch ? Importance.high : Importance.defaultImportance,
        priority: isDispatch ? Priority.high : Priority.defaultPriority,
        styleInformation: new BigTextStyleInformation(body),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      ),
    );

    try {
      await _plugin.show(
        id: ++_nextId,
        title: title,
        body: body,
        notificationDetails: details,
        payload: jsonEncode(data),
      );
    } on Object catch (e) {
      AppLogger.debug('local notification display skipped: $e');
    }
  }

  @override
  Future<void> showIncomingCall({required IncomingCallWakeup wakeup}) async {
    await initialize();
    final int remainingMs =
        (wakeup.expiresAtEpochMillis - clock.now().millisecondsSinceEpoch)
            .clamp(5000, 45000);

    final NotificationDetails details = new NotificationDetails(
      android: new AndroidNotificationDetails(
        NotificationChannelIds.calls,
        'Incoming voice calls',
        icon: _smallIcon,
        color: _accentColor,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.call,
        timeoutAfter: remainingMs,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );

    final Map<String, String> payload = <String, String>{
      'kind': 'CALL_INCOMING',
      'call_id': wakeup.callId,
      'conversation_id': wakeup.conversationId,
      'order_number': wakeup.orderNumber,
      'caller_principal_id': wakeup.callerPrincipalId,
      'expires_at_ms': wakeup.expiresAtEpochMillis.toString(),
    };

    try {
      await _plugin.show(
        id: callNotificationId(wakeup.callId),
        title: 'Incoming Kinetix call',
        body: 'Order ${wakeup.orderNumber} — tap to answer',
        notificationDetails: details,
        payload: jsonEncode(payload),
      );
    } on Object catch (e) {
      AppLogger.debug('incoming call notification display skipped: $e');
    }
  }

  @override
  Future<void> cancelIncomingCall({required String callId}) async {
    await initialize();
    try {
      await _plugin.cancel(id: callNotificationId(callId));
    } on Object catch (e) {
      AppLogger.debug('incoming call notification cancel skipped: $e');
    }
  }

  @override
  @disposeMethod
  Future<void> dispose() async {
    if (!_taps.isClosed) {
      await _taps.close();
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    final String? rawPayload = response.payload;
    if (rawPayload == null || rawPayload.trim().isEmpty) {
      _emitTap(const GeneralNotificationTap());

      return;
    }

    try {
      final Object? decoded = jsonDecode(rawPayload);
      if (decoded is! Map<String, dynamic>) {
        _emitTap(const GeneralNotificationTap());

        return;
      }

      final Map<String, String> data = <String, String>{
        for (final MapEntry<String, dynamic> entry in decoded.entries)
          if (entry.value != null) entry.key: entry.value.toString(),
      };

      _emitTap(PushNotificationTap.fromPushData(data));
    } on Object {
      _emitTap(const GeneralNotificationTap());
    }
  }

  void _emitTap(PushNotificationTap tap) {
    if (!_taps.isClosed) {
      _taps.add(tap);
    }
  }

  static int callNotificationId(String callId) {
    return _callNotificationBaseId + (callId.hashCode & 0x7FFF);
  }
}
