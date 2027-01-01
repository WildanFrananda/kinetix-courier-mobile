import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';

@immutable
sealed class PresentUiState {
  const PresentUiState();
}

@immutable
class PresentScanning extends PresentUiState {
  const PresentScanning({this.error});

  final Failure? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PresentScanning && other.error == error);
  }

  @override
  int get hashCode => error.hashCode;
}

@immutable
class PresentAsking extends PresentUiState {
  const PresentAsking(this.offer, {this.error});

  final PresentationOffer offer;
  final Failure? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PresentAsking &&
            other.offer == offer &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(offer, error);
}

@immutable
class PresentProving extends PresentUiState {
  const PresentProving(this.offer);

  final PresentationOffer offer;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PresentProving && other.offer == offer);
  }

  @override
  int get hashCode => offer.hashCode;
}

@immutable
class PresentAnswering extends PresentUiState {
  const PresentAnswering(
    this.offer,
    this.answer,
    this.frame, {
    this.paused = false,
  });

  final PresentationOffer offer;
  final PresentedAnswer answer;
  final int frame;
  final bool paused;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PresentAnswering &&
            other.offer == offer &&
            other.answer == answer &&
            other.frame == frame &&
            other.paused == paused);
  }

  @override
  int get hashCode => Object.hash(offer, answer, frame, paused);
}
