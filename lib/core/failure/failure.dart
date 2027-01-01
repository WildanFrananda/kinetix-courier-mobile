import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/bot_challenge_reason.dart';

part 'admin_account_failure.dart';
part 'app_update_required_failure.dart';
part 'auth_failure.dart';
part 'bot_challenge_required_failure.dart';
part 'bot_challenge_unavailable_failure.dart';
part 'challenge_spent_failure.dart';
part 'channel_failure.dart';
part 'credential_failure.dart';
part 'network_failure.dart';
part 'pending_approval_failure.dart';
part 'permission_failure.dart';
part 'pod_photo_failure.dart';
part 'refused_failure.dart';
part 'registration_incomplete_failure.dart';
part 'service_unavailable_failure.dart';
part 'sign_in_delayed_failure.dart';
part 'timeout_failure.dart';
part 'unreadable_answer_failure.dart';
part 'untrusted_client_failure.dart';
part 'validation_failure.dart';

@immutable
sealed class Failure {
  const Failure();

  static Failure fromReason(String? reason) =>
      new ChannelFailure(reason ?? 'unknown');
}
