import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';

@immutable
sealed class OrderUiState {
  const OrderUiState();
}

@immutable
class OrderShowing extends OrderUiState {
  const OrderShowing(
    this.order, {
    this.submitting = false,
    this.photoUploading = false,
    this.openingChat = false,
    this.podPhotoUrl,
    this.localPodPhotoBytes,
    this.podSignature,
    this.error,
  });

  final Order order;
  final bool submitting;
  final bool photoUploading;
  final bool openingChat;
  final String? podPhotoUrl;
  final Uint8List? localPodPhotoBytes;
  final String? podSignature;
  final Failure? error;

  bool get canDeliver =>
      podPhotoUrl != null &&
      podSignature != null &&
      !photoUploading &&
      !submitting;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is OrderShowing &&
            other.order == order &&
            other.submitting == submitting &&
            other.photoUploading == photoUploading &&
            other.openingChat == openingChat &&
            other.podPhotoUrl == podPhotoUrl &&
            listEquals(other.localPodPhotoBytes, localPodPhotoBytes) &&
            other.podSignature == podSignature &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(
    order,
    submitting,
    photoUploading,
    openingChat,
    podPhotoUrl,
    localPodPhotoBytes == null ? null : Object.hashAll(localPodPhotoBytes!),
    podSignature,
    error,
  );
}

@immutable
class OrderCancelled extends OrderUiState {
  const OrderCancelled();

  @override
  bool operator ==(Object other) => other is OrderCancelled;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class OrderUnassigned extends OrderUiState {
  const OrderUnassigned();

  @override
  bool operator ==(Object other) => other is OrderUnassigned;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class OrderNoLongerActive extends OrderUiState {
  const OrderNoLongerActive();

  @override
  bool operator ==(Object other) => other is OrderNoLongerActive;

  @override
  int get hashCode => runtimeType.hashCode;
}
