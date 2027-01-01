import 'dart:convert';
import 'dart:io' show HttpStatus;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/retry_mixin.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/channel/channel_client.dart';
import 'package:kinetix_courier/services/channel/channel_event.dart';
import 'package:kinetix_courier/services/channel/channel_reply.dart';
import 'package:kinetix_courier/services/channel/push_timeout_exception.dart';
import 'package:kinetix_courier/services/storage/pod_photo_picker.dart';
import 'package:kinetix_courier/services/storage/pod_photo_uploader.dart';
import 'package:kinetix_courier/services/storage/proof_draft_store.dart';
import 'package:kinetix_courier/state/order/job_update.dart';

@LazySingleton(as: OrderRepository)
class OrderRepositoryImpl with RetryMixin implements OrderRepository {
  OrderRepositoryImpl(
    this._channel,
    this._uploader,
    this._drafts,
    this._photoPicker,
    this._api,
    this._tokens,
    this._renewer,
  );

  static String _sha256Hex(Uint8List bytes) => sha256.convert(bytes).toString();

  static String _encodePngDataUri(Uint8List bytes) =>
      'data:image/png;base64,${base64Encode(bytes)}';

  static const List<int> _jpegMagic = <int>[0xFF, 0xD8, 0xFF];
  static const List<int> _pngMagic = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];
  static const String _proofUnverifiable = 'proof_unverifiable';
  static const String _pendingApproval = 'pending_approval';

  final ChannelClient _channel;
  final PodPhotoUploader _uploader;
  final ProofDraftStore _drafts;
  final PodPhotoPicker _photoPicker;
  final DriverApi _api;
  final TokenStore _tokens;
  final SessionRenewer _renewer;
  final Map<String, Uint8List> _localPodPhotos = <String, Uint8List>{};

  String? _photoCacheKey(OrderId orderId) {
    final CourierPrincipalId? courier = _channel.courierPrincipalId;
    if (courier == null) {
      return null;
    }

    return '${courier.value}:${orderId.value}';
  }

  @override
  Uint8List? cachedPodPhotoBytes(OrderId orderId) {
    final String? key = _photoCacheKey(orderId);

    return key == null ? null : _localPodPhotos[key];
  }

  @override
  Stream<JobUpdate> watchJobs() {
    return _channel.events.expand<JobUpdate>((ChannelEvent e) {
      final JobUpdate? update = _toJobUpdate(e);

      return update == null ? const <JobUpdate>[] : <JobUpdate>[update];
    });
  }

  @override
  Future<Result<CourierDispatchPage>> listDispatches({
    String? status,
    int? limit,
    int? before,
  }) async {
    final DriverSession? session = await _tokens.read();

    if (session == null) {
      return const Err<CourierDispatchPage>(AuthFailure());
    }

    final Result<dynamic> response = await _authorized(
      session.token,
      (String bearer) =>
          _api.dispatches(bearer, status: status, limit: limit, before: before),
    );

    return switch (response) {
      Ok<dynamic>(:final dynamic value) => _parseDispatchPage(value),
      Err<dynamic>(:final Failure failure) => new Err<CourierDispatchPage>(
        failure,
      ),
    };
  }

  @override
  Future<Result<Unit>> pickup(OrderId orderId) => retry(
    () => _lifecycle(() => _channel.pickup(orderId.value)),
    maxAttempts: null,
    stillWanted: _sessionHeld,
  );

  @override
  Future<Result<String?>> capturePodPhoto(OrderId orderId) async {
    final String? path;

    try {
      path = await _photoPicker.captureCameraPhoto();
    } on Object {
      return const Err<String?>(
        PodPhotoFailure(reason: PodPhotoFailureReason.cameraUnavailable),
      );
    }

    if (path == null) {
      return const Ok<String?>(null);
    }

    return switch (await attachPodPhoto(orderId, path)) {
      Ok<String>(:final String value) => new Ok<String?>(value),
      Err<String>(:final Failure failure) => new Err<String?>(failure),
    };
  }

  @override
  Future<Result<String>> attachPodPhoto(
    OrderId orderId,
    String localPath,
  ) async {
    final Uint8List bytes;

    try {
      bytes = await _uploader.read(localPath);
    } on Object {
      return const Err<String>(PodPhotoFailure());
    }

    if (!_hasMagic(bytes, _jpegMagic)) {
      return const Err<String>(
        PodPhotoFailure(reason: PodPhotoFailureReason.notJpeg),
      );
    }

    final String photoSha256 = await _runSha256(bytes);
    final ChannelReply reply;

    try {
      reply = await _channel.podUpload(orderId.value, photoSha256);
    } on Object {
      return const Err<String>(NetworkFailure());
    }

    if (!reply.isOk) {
      return new Err<String>(Failure.fromReason(reply.reason));
    }

    final PodUpload upload;

    try {
      upload = PodUpload.fromJson(reply.response);
    } on Object catch (e) {
      AppLogger.error(
        'matching sent an upload address this app cannot read',
        error: e,
      );

      return const Err<String>(PodPhotoFailure());
    }

    try {
      await _uploader.upload(upload.uploadUrl, bytes, upload.uploadHeaders);
    } on Object {
      return const Err<String>(PodPhotoFailure());
    }

    final String? cacheKey = _photoCacheKey(orderId);
    if (cacheKey != null) {
      _localPodPhotos[cacheKey] = bytes;
    }

    await _keepDraft(
      (CourierPrincipalId courier) =>
          _drafts.keepPhoto(courier, orderId, upload.photoUrl),
    );

    return new Ok<String>(upload.photoUrl);
  }

  @override
  Future<Result<String>> attachPodSignature(
    OrderId orderId,
    Uint8List pngBytes,
  ) async {
    if (pngBytes.isEmpty || !_hasMagic(pngBytes, _pngMagic)) {
      return const Err<String>(
        PodPhotoFailure(reason: PodPhotoFailureReason.signatureInvalid),
      );
    }

    final String encoded = await _runEncodePng(pngBytes);

    await keepSignature(orderId, encoded);

    return new Ok<String>(encoded);
  }

  @override
  Future<DeliveryProofDraft> proofDraft(OrderId orderId) async {
    final CourierPrincipalId? courier = _channel.courierPrincipalId;

    if (courier == null) {
      return const DeliveryProofDraft();
    }

    try {
      return await _drafts.read(courier, orderId);
    } on Object catch (e) {
      AppLogger.error('the kept proof of delivery could not be read', error: e);

      return const DeliveryProofDraft();
    }
  }

  @override
  Future<void> keepSignature(OrderId orderId, String podSignature) {
    return _keepDraft(
      (CourierPrincipalId courier) =>
          _drafts.keepSignature(courier, orderId, podSignature),
    );
  }

  @override
  Future<void> discardProofDraft(OrderId orderId) {
    final String? cacheKey = _photoCacheKey(orderId);
    if (cacheKey != null) {
      _localPodPhotos.remove(cacheKey);
    }

    return _keepDraft(
      (CourierPrincipalId courier) => _drafts.forget(courier, orderId),
    );
  }

  @override
  Future<Result<Unit>> delivered(
    OrderId orderId, {
    required String podPhotoUrl,
    required String podSignature,
  }) async {
    final Result<Unit> delivered = await retry(
      () => _lifecycle(
        () => _channel.delivered(
          orderId.value,
          podPhotoUrl: podPhotoUrl,
          podSignature: podSignature,
        ),
      ),
      maxAttempts: null,
      retryIf: _worthRetryingDelivery,
      stillWanted: _sessionHeld,
    );

    if (delivered is Ok<Unit>) {
      await discardProofDraft(orderId);
    }

    return delivered;
  }

  static Future<String> _runSha256(Uint8List bytes) {
    return Isolate.run<String>(() => _sha256Hex(bytes));
  }

  static Future<String> _runEncodePng(Uint8List bytes) {
    return Isolate.run<String>(() => _encodePngDataUri(bytes));
  }

  bool _sessionHeld() => _channel.courierPrincipalId != null;

  Future<Result<dynamic>> _authorized(
    String accessToken,
    Future<dynamic> Function(String bearer) call,
  ) async {
    try {
      return new Ok<dynamic>(await call('Bearer $accessToken'));
    } on DioException catch (e) {
      if (e.response?.statusCode != HttpStatus.unauthorized) {
        return new Err<dynamic>(_dispatchFailure(e.response));
      }
    } on Object {
      return const Err<dynamic>(NetworkFailure());
    }

    switch (await _renewer.renew()) {
      case Ok<DriverSession>(:final DriverSession value):
        try {
          return new Ok<dynamic>(await call('Bearer ${value.token}'));
        } on DioException catch (e) {
          return new Err<dynamic>(_dispatchFailure(e.response));
        } on Object {
          return const Err<dynamic>(NetworkFailure());
        }
      case Err<DriverSession>(:final Failure failure):
        return new Err<dynamic>(failure);
    }
  }

  Failure _dispatchFailure(Response<dynamic>? response) {
    final Object? body = response?.data;
    final Object? error = body is Map<dynamic, dynamic> ? body['error'] : null;

    return switch (response?.statusCode) {
      null => const NetworkFailure(),
      HttpStatus.forbidden when error == _pendingApproval =>
        const PendingApprovalFailure(),
      HttpStatus.notFound => const RegistrationIncompleteFailure(),
      HttpStatus.unauthorized || HttpStatus.forbidden => const AuthFailure(
        reason: AuthFailureReason.fleetRefused,
      ),
      HttpStatus.badRequest => const RefusedFailure(
        reason: RefusedReason.invalidDispatchFilter,
      ),
      _ => const ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.dispatches,
      ),
    };
  }

  Result<CourierDispatchPage> _parseDispatchPage(Object? raw) {
    if (raw is! Map<dynamic, dynamic>) {
      return const Err<CourierDispatchPage>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.dispatches),
      );
    }

    final Object? items = raw['data'];
    final Object? rawNext = raw['nextCursor'];

    if (items is! List<dynamic> || (rawNext != null && rawNext is! int)) {
      return const Err<CourierDispatchPage>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.dispatches),
      );
    }

    final List<Order> orders = <Order>[];

    for (final Object? entry in items) {
      final Order? order = _orderOf(entry);
      if (order != null) {
        orders.add(order);
      }
    }

    return new Ok<CourierDispatchPage>(
      new CourierDispatchPage(orders: orders, nextCursor: rawNext as int?),
    );
  }

  Future<void> _keepDraft(
    Future<void> Function(CourierPrincipalId courier) change,
  ) async {
    final CourierPrincipalId? courier = _channel.courierPrincipalId;

    if (courier == null) {
      return;
    }

    try {
      await change(courier);
    } on Object catch (e) {
      AppLogger.error('the proof of delivery could not be kept', error: e);
    }
  }

  bool _worthRetryingDelivery(Failure failure) {
    return failure is NetworkFailure ||
        failure is TimeoutFailure ||
        (failure is ChannelFailure && failure.reason == _proofUnverifiable);
  }

  Future<Result<Unit>> _lifecycle(
    Future<ChannelReply> Function() action,
  ) async {
    try {
      final ChannelReply reply = await action();

      return reply.isOk
          ? const Ok<Unit>(Unit.unit)
          : new Err<Unit>(Failure.fromReason(reply.reason));
    } on PushTimeoutException {
      return const Err<Unit>(TimeoutFailure());
    } on Object {
      return const Err<Unit>(NetworkFailure());
    }
  }

  bool _hasMagic(Uint8List bytes, List<int> magic) {
    if (bytes.length < magic.length) {
      return false;
    }

    for (int i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) {
        return false;
      }
    }

    return true;
  }

  JobUpdate? _toJobUpdate(ChannelEvent e) {
    return switch (e.event) {
      'matching.job.snapshot' => _snapshot(e.payload),
      'matching.job.assigned' => _assigned(e.payload['order']),
      'matching.job.updated' => _updated(e.payload['order']),
      'matching.job.unassigned' => _unassigned(e.payload),
      _ => null,
    };
  }

  JobUpdate? _snapshot(Map<String, dynamic> payload) {
    final Object? rawList = payload['activeOrders'];

    if (rawList is List<dynamic>) {
      final List<Order> orders = <Order>[
        for (final Object? entry in rawList) ?_orderOf(entry),
      ];

      if (orders.isNotEmpty) {
        return new JobActive(orders.first, activeOrders: orders);
      }

      if (payload['activeOrder'] == null) {
        return const JobNone();
      }
    }

    return _activeOrder(payload['activeOrder']);
  }

  JobUpdate? _activeOrder(Object? raw) {
    if (raw == null) {
      return const JobNone();
    }

    final Order? order = _orderOf(raw);

    return order == null
        ? null
        : new JobActive(order, activeOrders: <Order>[order]);
  }

  JobUpdate? _assigned(Object? raw) {
    final Order? order = _orderOf(raw);

    return order == null ? null : new JobActive(order);
  }

  JobUpdate? _updated(Object? raw) {
    if (raw is! Map<dynamic, dynamic>) {
      return null;
    }

    final Map<String, dynamic> payload = raw.cast<String, dynamic>();
    final Object? id = payload['id'];

    if (id is int &&
        (payload['status'] == 'pending' || payload['assignedAt'] == null)) {
      return new JobUnassigned(new OrderId(id));
    }

    final Order? order = _orderOf(payload);

    if (order == null) {
      return null;
    }

    return order.status == OrderStatus.cancelled
        ? new JobCancelled(order.id)
        : new JobActive(order);
  }

  JobUpdate? _unassigned(Map<String, dynamic> payload) {
    final Object? id = payload['id'];

    return id is int ? new JobUnassigned(new OrderId(id)) : null;
  }

  Order? _orderOf(Object? raw) {
    if (raw is! Map<dynamic, dynamic>) {
      return null;
    }

    final Map<String, dynamic> json = raw.cast<String, dynamic>();

    if (json['status'] == 'pending' || json['assignedAt'] == null) {
      return null;
    }

    try {
      return Order.fromJson(json);
    } on Object catch (e) {
      AppLogger.error('dropped a job this app cannot read', error: e);

      return null;
    }
  }
}
