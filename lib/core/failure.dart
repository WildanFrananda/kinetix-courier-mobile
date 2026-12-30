import 'package:kinetix_courier/core/bot_challenge_reason.dart';

sealed class Failure {
  const Failure();

  String get message;
}

class NetworkFailure extends Failure {
  const NetworkFailure();

  @override
  String get message => 'network unavailable';
}

class AuthFailure extends Failure {
  const AuthFailure([this.message = 'session expired']);

  @override
  final String message;
}

class ChannelFailure extends Failure {
  const ChannelFailure(this.reason);

  static const Map<String, String> _explanations = <String, String>{
    'ahead_of_server_clock':
        'Positions kept while offline were refused because the phone clock is '
        'ahead. Set the date and time automatically.',
    'forbidden': 'That job belongs to another courier.',
    'invalid_order_id': 'The job number was not accepted.',
    'invalid_photo_hash': 'The photo could not be prepared; take it again.',
    'invalid_proof': 'The photo could not be verified; take it again.',
    'invalid_status': 'That availability is not accepted.',
    'invalid_telemetry':
        "Your position was refused. Check that the phone's date and time are "
        'set automatically.',
    'invalid_transition': 'This job cannot move to that step now.',
    'no_active_job': 'You can only be busy while carrying a job.',
    'not_found': 'That job no longer exists.',
    'pending_approval': 'Your account is waiting for approval.',
    'proof_unverifiable':
        'The photo could not be checked just now. Try again in a moment.',
    'rate_limited': 'Too many updates were sent; slowing down.',
    'signature_required': "The receiver's signature is required.",
    'unlinked': 'This account is not linked to a courier in the fleet.',
  };

  final String reason;

  @override
  String get message => _explanations[reason] ?? reason;
}

class TimeoutFailure extends Failure {
  const TimeoutFailure();

  @override
  String get message => 'request timed out';
}

class PermissionFailure extends Failure {
  const PermissionFailure([this.message = 'location permission denied']);

  @override
  final String message;
}

class PodPhotoFailure extends Failure {
  const PodPhotoFailure([this.message = 'the photo could not be uploaded']);

  @override
  final String message;
}

class PendingApprovalFailure extends Failure {
  const PendingApprovalFailure();

  @override
  String get message => 'account pending approval';
}

class RegistrationIncompleteFailure extends Failure {
  const RegistrationIncompleteFailure();

  @override
  String get message => 'vehicle registration was never completed';
}

class RefusedFailure extends Failure {
  const RefusedFailure(this.message);

  @override
  final String message;
}

class ServiceUnavailableFailure extends Failure {
  const ServiceUnavailableFailure(this.message);

  @override
  final String message;
}

class UnreadableAnswerFailure extends Failure {
  const UnreadableAnswerFailure(this.message);

  @override
  final String message;
}

class UntrustedClientFailure extends Failure {
  const UntrustedClientFailure([
    this.message =
        'This copy of the app could not prove it is the genuine Kinetix courier '
        'app. Install it from Google Play or the App Store.',
  ]);

  @override
  final String message;
}

class BotChallengeRequiredFailure extends Failure {
  const BotChallengeRequiredFailure(this.reason, {this.challengePath});

  final BotChallengeReason reason;
  final String? challengePath;

  @override
  String get message => switch (reason) {
    BotChallengeReason.required =>
      'Please complete the security check to continue.',
    BotChallengeReason.failed =>
      'Security verification failed. Please try again.',
  };
}

class BotChallengeUnavailableFailure extends Failure {
  const BotChallengeUnavailableFailure();

  @override
  String get message => 'Security verification is unavailable in this build.';
}

class SignInDelayedFailure extends Failure {
  const SignInDelayedFailure(this.wait);

  final Duration wait;

  @override
  String get message => tryAgainIn(wait);

  static String tryAgainIn(Duration left) {
    final int milliseconds = left.inMilliseconds;
    final int seconds = milliseconds <= Duration.millisecondsPerSecond
        ? 1
        : (milliseconds + Duration.millisecondsPerSecond - 1) ~/
              Duration.millisecondsPerSecond;

    return 'Too many sign-in attempts. Try again in $seconds '
        '${seconds == 1 ? 'second' : 'seconds'}.';
  }
}

class ChallengeSpentFailure extends Failure {
  const ChallengeSpentFailure(this.message);

  @override
  final String message;
}

class AdminAccountFailure extends Failure {
  const AdminAccountFailure();

  @override
  String get message =>
      'This is an administrator account, and this app is for couriers. Sign '
      'in with a courier account.';
}

class AppUpdateRequiredFailure extends Failure {
  const AppUpdateRequiredFailure({this.minimumVersion, this.storeUrl});

  final String? minimumVersion;
  final String? storeUrl;

  @override
  String get message => minimumVersion != null
      ? 'Version $minimumVersion or newer is required to continue.'
      : 'Identity does not accept this version of the app.';
}

Failure failureFromReason(String? reason) =>
    new ChannelFailure(reason ?? 'unknown');

class CredentialFailure extends Failure {
  const CredentialFailure(this.reason);

  static const Map<String, String> _explanations = <String, String>{
    'NO_DELIVERIES': 'A credential needs at least one delivered job.',
    'ISSUED_TODAY':
        'A credential was already issued today on another phone. Try again '
        'tomorrow.',
    'FACTS_UNAVAILABLE':
        'Your deliveries and ratings are being updated. Try again in a minute.',
    'COURIER_REQUIRED': 'Only a courier account holds a courier credential.',
    'REGISTRY_UNAVAILABLE':
        'Credentials cannot be checked now. Try again later.',
    'not_issued_yet':
        'Your credential is still being issued. It is usually ready within a '
        'minute.',
    'no_credential': 'Ask for your credential first.',
    'not_a_request': 'That code is not a request to show a credential.',
    'other_registry':
        'That request is for credentials this app does not hold. Ask the '
        'verifier for a new code.',
    'unknown_predicate':
        'That request asks for something this phone does not know yet. Open '
        'the credential screen to update it, then scan again.',
    'insecure_answer':
        'That request does not say where to send the answer safely.',
    'holder_failed': 'The credential could not be shown. Try again.',
    'storage_failed':
        'This phone could not keep what seal sent. Open the credential '
        'screen again.',
  };

  final String reason;

  @override
  String get message => _explanations[reason] ?? reason;
}
