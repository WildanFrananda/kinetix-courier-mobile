import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/auth/two_factor_setup.dart';

enum TwoFactorActionFeedback { enabled, disabled }

@immutable
class TwoFactorSettingsState {
  const TwoFactorSettingsState({
    required this.email,
    required this.isTwoFactorEnabled,
    this.pendingSetup,
    this.submitting = false,
    this.error,
    this.feedback,
  });

  final String email;
  final bool isTwoFactorEnabled;
  final TwoFactorSetup? pendingSetup;
  final bool submitting;
  final Failure? error;
  final TwoFactorActionFeedback? feedback;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is TwoFactorSettingsState &&
            other.email == email &&
            other.isTwoFactorEnabled == isTwoFactorEnabled &&
            other.pendingSetup == pendingSetup &&
            other.submitting == submitting &&
            other.error == error &&
            other.feedback == feedback);
  }

  @override
  int get hashCode => Object.hash(
    email,
    isTwoFactorEnabled,
    pendingSetup,
    submitting,
    error,
    feedback,
  );
}
