import 'package:kinetix_courier/core/failure/bot_challenge_reason.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/generated/l10n/app_localizations.dart';

abstract final class FailureMessageMapper {
  static String resolve(AppLocalizations l10n, Failure failure) {
    return switch (failure) {
      NetworkFailure() => l10n.errorNetworkUnavailable,
      TimeoutFailure() => l10n.errorRequestTimedOut,
      AuthFailure(:final AuthFailureReason reason) => switch (reason) {
        AuthFailureReason.sessionExpired => l10n.errorAuthSessionExpired,
        AuthFailureReason.invalidCredentials =>
          l10n.errorAuthInvalidCredentials,
        AuthFailureReason.fleetRefused => l10n.errorAuthFleetRefused,
        AuthFailureReason.otherClient => l10n.errorAuthOtherClient,
        AuthFailureReason.untrustedClient => l10n.errorUntrustedClient,
        AuthFailureReason.renewalLost => l10n.errorAuthRenewalLost,
      },
      ChannelFailure(:final String reason) => _channelMessage(l10n, reason),
      PermissionFailure(:final PermissionFailureReason reason) =>
        switch (reason) {
          PermissionFailureReason.denied => l10n.errorPermissionDenied,
          PermissionFailureReason.deniedForever =>
            l10n.errorPermissionDeniedForever,
          PermissionFailureReason.serviceDisabled =>
            l10n.errorPermissionServiceDisabled,
          PermissionFailureReason.unavailable =>
            l10n.errorPermissionUnavailable,
        },
      PodPhotoFailure(:final PodPhotoFailureReason reason) => switch (reason) {
        PodPhotoFailureReason.uploadFailed => l10n.errorPodPhotoUploadFailed,
        PodPhotoFailureReason.cameraUnavailable =>
          l10n.errorPodCameraUnavailable,
        PodPhotoFailureReason.notJpeg => l10n.errorPodPhotoNotJpeg,
        PodPhotoFailureReason.signatureInvalid => l10n.errorPodSignatureInvalid,
      },
      PendingApprovalFailure() => l10n.errorPendingApproval,
      RegistrationIncompleteFailure() => l10n.errorRegistrationIncomplete,
      RefusedFailure(:final RefusedReason reason) => switch (reason) {
        RefusedReason.checkCredentials => l10n.errorRefusedCheckCredentials,
        RefusedReason.wrongPassword => l10n.errorRefusedWrongPassword,
        RefusedReason.wrongTwoFactorCode => l10n.errorRefusedWrongTwoFactorCode,
        RefusedReason.twoFactorCodeReused =>
          l10n.errorRefusedTwoFactorCodeReused,
        RefusedReason.twoFactorAlreadyEnabled =>
          l10n.errorRefusedTwoFactorAlreadyEnabled,
        RefusedReason.twoFactorNotEnabled =>
          l10n.errorRefusedTwoFactorNotEnabled,
        RefusedReason.twoFactorSetupRequired =>
          l10n.errorRefusedTwoFactorSetupRequired,
        RefusedReason.invalidTwoFactorCodeFormat =>
          l10n.errorRefusedInvalidTwoFactorFormat,
        RefusedReason.checkRegistrationDetails =>
          l10n.errorRefusedCheckRegistration,
        RefusedReason.emailAlreadyExists => l10n.errorRefusedEmailExists,
        RefusedReason.invalidDispatchFilter =>
          l10n.errorRefusedInvalidDispatchFilter,
        RefusedReason.tooManyAttempts => l10n.errorRefusedTooManyAttempts,
        RefusedReason.notificationDeviceRejected =>
          l10n.errorRefusedNotificationDeviceRejected,
        RefusedReason.notificationVerificationFailed =>
          l10n.errorRefusedNotificationVerificationFailed,
        RefusedReason.notificationRateLimited =>
          l10n.errorRefusedNotificationRateLimited,
        RefusedReason.chatConversationNotFound =>
          l10n.errorRefusedChatConversationNotFound,
        RefusedReason.chatUnknownPrincipal =>
          l10n.errorRefusedChatUnknownPrincipal,
        RefusedReason.chatConversationWithSelf =>
          l10n.errorRefusedChatConversationWithSelf,
        RefusedReason.chatRateLimited => l10n.errorRefusedChatRateLimited,
        RefusedReason.chatCommandRefused => l10n.errorRefusedChatCommandRefused,
        RefusedReason.generic => l10n.errorRefusedGeneric,
      },
      ServiceUnavailableFailure(:final ServiceUnavailableReason reason) =>
        switch (reason) {
          ServiceUnavailableReason.generic =>
            l10n.errorServiceUnavailableGeneric,
          ServiceUnavailableReason.fleet => l10n.errorServiceUnavailableFleet,
          ServiceUnavailableReason.signIn => l10n.errorServiceUnavailableSignIn,
          ServiceUnavailableReason.secondFactor =>
            l10n.errorServiceUnavailableSecondFactor,
          ServiceUnavailableReason.registration =>
            l10n.errorServiceUnavailableRegistration,
          ServiceUnavailableReason.dispatches =>
            l10n.errorServiceUnavailableDispatches,
          ServiceUnavailableReason.wallet => l10n.errorServiceUnavailableWallet,
          ServiceUnavailableReason.notifications =>
            l10n.errorServiceUnavailableNotifications,
          ServiceUnavailableReason.chat => l10n.errorServiceUnavailableChat,
          ServiceUnavailableReason.noProof =>
            l10n.errorServiceUnavailableNoProof,
          ServiceUnavailableReason.proofUnverifiable =>
            l10n.errorServiceUnavailableProofUnverifiable,
        },
      UnreadableAnswerFailure(:final UnreadableAnswerSource source) =>
        switch (source) {
          UnreadableAnswerSource.generic => l10n.errorUnreadableGeneric,
          UnreadableAnswerSource.identity => l10n.errorUnreadableIdentity,
          UnreadableAnswerSource.identitySession =>
            l10n.errorUnreadableIdentitySession,
          UnreadableAnswerSource.identityRegistration =>
            l10n.errorUnreadableIdentityRegistration,
          UnreadableAnswerSource.fleet => l10n.errorUnreadableFleet,
          UnreadableAnswerSource.dispatches => l10n.errorUnreadableDispatches,
          UnreadableAnswerSource.wallet => l10n.errorUnreadableWallet,
          UnreadableAnswerSource.notifications =>
            l10n.errorUnreadableNotifications,
          UnreadableAnswerSource.chat => l10n.errorUnreadableChat,
          UnreadableAnswerSource.seal => l10n.errorUnreadableSeal,
        },
      UntrustedClientFailure() => l10n.errorUntrustedClient,
      BotChallengeRequiredFailure(:final BotChallengeReason reason) =>
        switch (reason) {
          BotChallengeReason.required => l10n.errorBotChallengeRequired,
          BotChallengeReason.failed => l10n.errorBotChallengeFailed,
        },
      BotChallengeUnavailableFailure() => l10n.errorBotChallengeUnavailable,
      SignInDelayedFailure(:final int waitSeconds) => l10n.errorSignInDelayed(
        waitSeconds,
      ),
      ChallengeSpentFailure(:final ChallengeSpentReason reason) =>
        switch (reason) {
          ChallengeSpentReason.spent => l10n.errorChallengeSpent,
          ChallengeSpentReason.exhausted => l10n.errorChallengeExhausted,
        },
      AdminAccountFailure() => l10n.errorAdminAccount,
      AppUpdateRequiredFailure(:final String? minimumVersion) =>
        minimumVersion != null
            ? l10n.errorAppUpdateRequiredVersion(minimumVersion)
            : l10n.errorAppUpdateRequiredGeneric,
      CredentialFailure(:final String reason) => _credentialMessage(
        l10n,
        reason,
      ),
      ValidationFailure(:final ValidationReason reason) => switch (reason) {
        ValidationReason.emailAndPasswordRequired =>
          l10n.errorValidationEmailAndPasswordRequired,
        ValidationReason.passwordRequired =>
          l10n.errorValidationPasswordRequired,
        ValidationReason.twoFactorCodeSixDigits =>
          l10n.errorValidationTwoFactorSixDigits,
        ValidationReason.twoFactorCodeExpired =>
          l10n.errorValidationTwoFactorExpired,
        ValidationReason.allFieldsRequired =>
          l10n.errorValidationAllFieldsRequired,
        ValidationReason.invalidEmail => l10n.errorValidationInvalidEmail,
        ValidationReason.fullNameLength => l10n.errorValidationFullNameLength,
        ValidationReason.invalidPhone => l10n.errorValidationInvalidPhone,
        ValidationReason.vehiclePlateTooLong =>
          l10n.errorValidationVehiclePlateTooLong,
        ValidationReason.capacityOutOfRange =>
          l10n.errorValidationCapacityOutOfRange,
        ValidationReason.passwordTooShort =>
          l10n.errorValidationPasswordTooShort,
        ValidationReason.passwordTooLongBytes =>
          l10n.errorValidationPasswordTooLongBytes,
        ValidationReason.chatMessageEmpty =>
          l10n.errorValidationChatMessageEmpty,
        ValidationReason.chatMessageTooLong =>
          l10n.errorValidationChatMessageTooLong,
        ValidationReason.chatMessageInvalidChars =>
          l10n.errorValidationChatMessageInvalidChars,
        ValidationReason.chatConversationInvalid =>
          l10n.errorValidationChatConversationInvalid,
      },
    };
  }

  static String _channelMessage(AppLocalizations l10n, String reason) {
    return switch (reason) {
      'ahead_of_server_clock' => l10n.errorChannelAheadOfServerClock,
      'forbidden' => l10n.errorChannelForbidden,
      'invalid_order_id' => l10n.errorChannelInvalidOrderId,
      'invalid_photo_hash' => l10n.errorChannelInvalidPhotoHash,
      'invalid_proof' => l10n.errorChannelInvalidProof,
      'invalid_status' => l10n.errorChannelInvalidStatus,
      'invalid_telemetry' => l10n.errorChannelInvalidTelemetry,
      'invalid_transition' => l10n.errorChannelInvalidTransition,
      'no_active_job' => l10n.errorChannelNoActiveJob,
      'not_found' => l10n.errorChannelNotFound,
      'pending_approval' => l10n.errorPendingApproval,
      'proof_unverifiable' => l10n.errorChannelProofUnverifiable,
      'rate_limited' => l10n.errorChannelRateLimited,
      'signature_required' => l10n.errorChannelSignatureRequired,
      'unlinked' => l10n.errorChannelUnlinked,
      _ => l10n.errorChannelUnknown(reason),
    };
  }

  static String _credentialMessage(AppLocalizations l10n, String reason) {
    return switch (reason) {
      'NO_DELIVERIES' => l10n.errorCredentialNoDeliveries,
      'ISSUED_TODAY' => l10n.errorCredentialIssuedToday,
      'FACTS_UNAVAILABLE' => l10n.errorCredentialFactsUnavailable,
      'COURIER_REQUIRED' => l10n.errorCredentialCourierRequired,
      'REGISTRY_UNAVAILABLE' => l10n.errorCredentialRegistryUnavailable,
      'not_issued_yet' => l10n.errorCredentialNotIssuedYet,
      'no_credential' => l10n.errorCredentialNoCredential,
      'not_a_request' => l10n.errorCredentialNotARequest,
      'other_registry' => l10n.errorCredentialOtherRegistry,
      'unknown_predicate' => l10n.errorCredentialUnknownPredicate,
      'insecure_answer' => l10n.errorCredentialInsecureAnswer,
      'holder_failed' => l10n.errorCredentialHolderFailed,
      'storage_failed' => l10n.errorCredentialStorageFailed,
      _ => l10n.errorCredentialUnknown(reason),
    };
  }
}
