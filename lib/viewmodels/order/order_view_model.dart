import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/services/device/maps_launcher.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/order/job_update.dart';
import 'package:kinetix_courier/state/order/order_ui_state.dart';

@injectable
class OrderViewModel extends ChangeNotifier with SafeNotifyMixin {
  OrderViewModel(this._router, this._orders, this._maps, this._chat);

  final AppRouterState _router;
  final OrderRepository _orders;
  final MapsLauncher _maps;
  final ChatRepository _chat;

  StreamSubscription<JobUpdate>? _jobSub;
  bool _bound = false;

  OrderUiState _state = const OrderNoLongerActive();

  OrderUiState get state => _state;

  Order? get _currentOrder => switch (_state) {
    OrderShowing(:final Order order) => order,
    _ => null,
  };

  String? get podPhotoUrl => switch (_state) {
    OrderShowing(:final String? podPhotoUrl) => podPhotoUrl,
    _ => null,
  };

  String? get podSignature => switch (_state) {
    OrderShowing(:final String? podSignature) => podSignature,
    _ => null,
  };

  bool get photoUploading => switch (_state) {
    OrderShowing(:final bool photoUploading) => photoUploading,
    _ => false,
  };

  bool get canDeliver => switch (_state) {
    final OrderShowing showing => showing.canDeliver,
    _ => false,
  };

  void bind(Order order) {
    if (_bound) {
      return;
    }

    _bound = true;
    final bool isActive =
        order.status == OrderStatus.assigned ||
        order.status == OrderStatus.pickedUp;
    _state = new OrderShowing(
      order,
      podPhotoUrl: order.podPhotoUrl,
      localPodPhotoBytes: isActive
          ? _orders.cachedPodPhotoBytes(order.id)
          : null,
      podSignature: order.podSignature,
    );
    if (isActive) {
      _jobSub = _orders.watchJobs().listen(_onJob);
      unawaited(_restoreDraft(order.id));
    }
  }

  Future<void> capturePhoto() async {
    final OrderShowing? showing = _showing;
    if (showing == null || showing.photoUploading) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: showing.submitting,
        photoUploading: true,
        podPhotoUrl: showing.podPhotoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: showing.podSignature,
      ),
    );

    final Result<String?> res = await _orders.capturePodPhoto(showing.order.id);

    if (isDisposed) {
      return;
    }

    final OrderShowing? after = _showing;
    if (after == null) {
      return;
    }

    res.fold(
      (String? photoUrl) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: false,
          podPhotoUrl: photoUrl ?? after.podPhotoUrl,
          localPodPhotoBytes: photoUrl != null
              ? _orders.cachedPodPhotoBytes(after.order.id)
              : after.localPodPhotoBytes,
          podSignature: after.podSignature,
        ),
      ),
      (Failure f) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: false,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
          error: f,
        ),
      ),
    );
  }

  Future<void> attachPhoto(String localPath) async {
    final OrderShowing? showing = _showing;
    if (showing == null) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: showing.submitting,
        photoUploading: true,
        podPhotoUrl: showing.podPhotoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: showing.podSignature,
      ),
    );

    final Result<String> res = await _orders.attachPodPhoto(
      showing.order.id,
      localPath,
    );

    if (isDisposed) {
      return;
    }

    final OrderShowing? after = _showing;
    if (after == null) {
      return;
    }

    res.fold(
      (String photoUrl) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: false,
          podPhotoUrl: photoUrl,
          localPodPhotoBytes: _orders.cachedPodPhotoBytes(after.order.id),
          podSignature: after.podSignature,
        ),
      ),
      (Failure f) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: false,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
          error: f,
        ),
      ),
    );
  }

  Future<void> saveSignatureBytes(Uint8List pngBytes) async {
    final OrderShowing? showing = _showing;
    if (showing == null) {
      return;
    }

    final Result<String> res = await _orders.attachPodSignature(
      showing.order.id,
      pngBytes,
    );

    if (isDisposed) {
      return;
    }

    final OrderShowing? after = _showing;
    if (after == null) {
      return;
    }

    res.fold(
      (String encoded) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: after.photoUploading,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: encoded,
        ),
      ),
      (Failure f) => _setState(
        new OrderShowing(
          after.order,
          submitting: after.submitting,
          photoUploading: after.photoUploading,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
          error: f,
        ),
      ),
    );
  }

  Future<void> setPodSignature(String signatureData) async {
    final OrderShowing? showing = _showing;
    if (showing == null) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: showing.submitting,
        photoUploading: showing.photoUploading,
        podPhotoUrl: showing.podPhotoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: signatureData,
        error: showing.error,
      ),
    );

    await _orders.keepSignature(showing.order.id, signatureData);
  }

  Future<void> pickup() async {
    final OrderShowing? showing = _showing;
    if (showing == null) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: true,
        photoUploading: showing.photoUploading,
        podPhotoUrl: showing.podPhotoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: showing.podSignature,
      ),
    );

    final Result<Unit> res = await _orders.pickup(showing.order.id);

    if (isDisposed) {
      return;
    }

    final OrderShowing? after = _showing;
    if (after == null) {
      return;
    }

    res.fold(
      (_) => _setState(
        new OrderShowing(
          after.order,
          submitting: false,
          photoUploading: after.photoUploading,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
        ),
      ),
      (Failure f) => _setState(
        new OrderShowing(
          after.order,
          submitting: false,
          photoUploading: after.photoUploading,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
          error: f,
        ),
      ),
    );
  }

  Future<void> delivered() async {
    final OrderShowing? showing = _showing;
    if (showing == null || !showing.canDeliver) {
      return;
    }

    final String photoUrl = showing.podPhotoUrl!;
    final String signature = showing.podSignature!;

    _setState(
      new OrderShowing(
        showing.order,
        submitting: true,
        photoUploading: showing.photoUploading,
        podPhotoUrl: photoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: signature,
      ),
    );

    final Result<Unit> res = await _orders.delivered(
      showing.order.id,
      podPhotoUrl: photoUrl,
      podSignature: signature,
    );

    if (isDisposed) {
      return;
    }

    res.fold((_) => _router.pop(), (Failure f) {
      final OrderShowing? after = _showing;
      if (after == null) {
        return;
      }

      _setState(
        new OrderShowing(
          after.order,
          submitting: false,
          photoUploading: after.photoUploading,
          podPhotoUrl: after.podPhotoUrl,
          localPodPhotoBytes: after.localPodPhotoBytes,
          podSignature: after.podSignature,
          error: f,
        ),
      );
    });
  }

  Future<void> navigateToPickup() async {
    final Order? o = _currentOrder;

    if (o != null) {
      await _maps.openCoordinates(o.pickup.latitude, o.pickup.longitude);
    }
  }

  Future<void> navigateToDropoff() async {
    final Order? o = _currentOrder;

    if (o != null) {
      await _maps.openCoordinates(o.dropoff.latitude, o.dropoff.longitude);
    }
  }

  Future<void> openMerchantChat({required String fallbackLabel}) async {
    final Order? order = _currentOrder;
    final String? principalId = order?.merchantPrincipalId?.trim();
    if (order == null || principalId == null || principalId.isEmpty) {
      return;
    }

    final String store = order.merchantStoreName?.trim() ?? '';
    await _openChatWith(
      counterpartPrincipalId: principalId,
      counterpartLabel: store.isNotEmpty ? store : fallbackLabel,
      orderNumber: order.orderNumber,
    );
  }

  Future<void> openBuyerChat({required String fallbackLabel}) async {
    final Order? order = _currentOrder;
    final String? principalId = order?.customerPrincipalId?.trim();
    if (order == null || principalId == null || principalId.isEmpty) {
      return;
    }

    final String recipient = order.recipientName?.trim() ?? '';
    await _openChatWith(
      counterpartPrincipalId: principalId,
      counterpartLabel: recipient.isNotEmpty ? recipient : fallbackLabel,
      orderNumber: order.orderNumber,
    );
  }

  Future<void> _openChatWith({
    required String counterpartPrincipalId,
    required String counterpartLabel,
    String? orderNumber,
  }) async {
    final OrderShowing? showing = _showing;
    if (showing == null || showing.openingChat || isDisposed) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: showing.submitting,
        photoUploading: showing.photoUploading,
        openingChat: true,
        podPhotoUrl: showing.podPhotoUrl,
        localPodPhotoBytes: showing.localPodPhotoBytes,
        podSignature: showing.podSignature,
      ),
    );

    final Result<ChatConversation> result = await _chat.openConversation(
      counterpartPrincipalId: counterpartPrincipalId,
      orderNumber: orderNumber,
    );
    if (isDisposed) {
      return;
    }

    final OrderShowing? after = _showing;
    if (after == null) {
      return;
    }

    switch (result) {
      case Ok<ChatConversation>(value: final ChatConversation conversation):
        _setState(
          new OrderShowing(
            after.order,
            submitting: after.submitting,
            photoUploading: after.photoUploading,
            openingChat: false,
            podPhotoUrl: after.podPhotoUrl,
            localPodPhotoBytes: after.localPodPhotoBytes,
            podSignature: after.podSignature,
          ),
        );
        _router.push(
          new ChatThreadRoute(
            conversationId: conversation.id,
            counterpartPrincipalId: conversation.counterpart,
            counterpartLabel: counterpartLabel,
            orderNumber: conversation.orderNumber ?? orderNumber,
            counterpartOnline: conversation.counterpartOnline,
          ),
        );
      case Err<ChatConversation>(:final Failure failure):
        _setState(
          new OrderShowing(
            after.order,
            submitting: after.submitting,
            photoUploading: after.photoUploading,
            openingChat: false,
            podPhotoUrl: after.podPhotoUrl,
            localPodPhotoBytes: after.localPodPhotoBytes,
            podSignature: after.podSignature,
            error: failure,
          ),
        );
    }
  }

  void back() => _router.pop();

  OrderShowing? get _showing =>
      _state is OrderShowing ? _state as OrderShowing : null;

  Future<void> _restoreDraft(OrderId orderId) async {
    final DeliveryProofDraft draft = await _orders.proofDraft(orderId);

    if (isDisposed) {
      return;
    }

    final OrderShowing? showing = _showing;
    if (showing == null || showing.order.id != orderId) {
      return;
    }

    _setState(
      new OrderShowing(
        showing.order,
        submitting: showing.submitting,
        photoUploading: showing.photoUploading,
        podPhotoUrl: showing.podPhotoUrl ?? draft.photoUrl,
        localPodPhotoBytes:
            showing.localPodPhotoBytes ?? _orders.cachedPodPhotoBytes(orderId),
        podSignature: showing.podSignature ?? draft.signature,
        error: showing.error,
      ),
    );
  }

  void _onJob(JobUpdate update) {
    final OrderShowing? showing = _showing;
    if (showing == null) {
      return;
    }

    final Order current = showing.order;
    final bool isActive =
        current.status == OrderStatus.assigned ||
        current.status == OrderStatus.pickedUp;
    if (!isActive) {
      return;
    }

    switch (update) {
      case JobActive(:final Order order) when order.id == current.id:
        _setState(
          new OrderShowing(
            order,
            submitting: showing.submitting,
            photoUploading: showing.photoUploading,
            podPhotoUrl: showing.podPhotoUrl,
            localPodPhotoBytes: showing.localPodPhotoBytes,
            podSignature: showing.podSignature,
            error: showing.error,
          ),
        );
      case JobActive(:final List<Order> activeOrders)
          when activeOrders.isNotEmpty:
        final Order? matching = activeOrders
            .where((Order item) => item.id == current.id)
            .firstOrNull;
        if (matching != null) {
          _setState(
            new OrderShowing(
              matching,
              submitting: showing.submitting,
              photoUploading: showing.photoUploading,
              podPhotoUrl: showing.podPhotoUrl,
              localPodPhotoBytes: showing.localPodPhotoBytes,
              podSignature: showing.podSignature,
              error: showing.error,
            ),
          );
        }
      case JobCancelled(:final OrderId id) when id == current.id:
        _end(const OrderCancelled(), current.id);
      case JobUnassigned(:final OrderId id) when id == current.id:
        _end(const OrderUnassigned(), current.id);
      case JobNone():
        _end(const OrderNoLongerActive(), current.id);
      case JobActive() || JobCancelled() || JobUnassigned():
        return;
    }
  }

  void _end(OrderUiState ended, OrderId orderId) {
    _setState(ended);
    unawaited(_orders.discardProofDraft(orderId));
  }

  void _setState(OrderUiState next) {
    _state = next;
    safeNotifyListeners();
  }

  @override
  void dispose() {
    unawaited(_jobSub?.cancel());
    super.dispose();
  }
}
