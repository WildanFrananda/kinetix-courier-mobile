import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';

@immutable
sealed class CredentialUiState {
  const CredentialUiState();
}

@immutable
class CredentialLoading extends CredentialUiState {
  const CredentialLoading();

  @override
  bool operator ==(Object other) => other is CredentialLoading;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class CredentialAbsent extends CredentialUiState {
  const CredentialAbsent({this.requesting = false, this.error});

  final bool requesting;
  final Failure? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CredentialAbsent &&
            other.requesting == requesting &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(requesting, error);
}

@immutable
class CredentialShowing extends CredentialUiState {
  const CredentialShowing(
    this.credential, {
    this.requesting = false,
    this.error,
  });

  final CourierCredential credential;
  final bool requesting;
  final Failure? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CredentialShowing &&
            other.credential == credential &&
            other.requesting == requesting &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(credential, requesting, error);
}
