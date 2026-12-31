// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kinetix Courier';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSave => 'Save';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonPullToRefresh => 'Pull to refresh';

  @override
  String get commonReleaseToRefresh => 'Release to refresh';

  @override
  String get commonRefreshing => 'Refreshing…';

  @override
  String get configErrorTitle => 'This build cannot start';

  @override
  String get configErrorBody =>
      'The app was built without settings it needs to reach the Kinetix edge and prove it is genuine, so it does not start.';

  @override
  String get splashLoadingSemantics => 'Starting Kinetix Courier';

  @override
  String get updateRequiredTitle => 'Update Required';

  @override
  String get updateRequiredHeading => 'Update the app';

  @override
  String updateRequiredBodyVersion(String minimumVersion) {
    return 'Kinetix Courier version $minimumVersion or newer is required. Install the latest version from Google Play or the App Store, then open it again.';
  }

  @override
  String get updateRequiredBodyGeneric =>
      'Kinetix no longer accepts this version of Kinetix Courier. Install the latest version from Google Play or the App Store, then open it again.';

  @override
  String get updateRequiredOpenStore => 'Open store';

  @override
  String get loginTitle => 'Driver Login';

  @override
  String get loginSubtitle =>
      'Sign in to connect to dispatch and receive deliveries.';

  @override
  String get loginTwoFactorPrompt =>
      'Enter the six-digit code from your authenticator app.';

  @override
  String get loginAuthCodeLabel => 'Authentication code';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginSubmitVerify => 'Verify';

  @override
  String get loginSubmitLogIn => 'Log in';

  @override
  String get loginLoadingVerify => 'Verifying code';

  @override
  String get loginLoadingSignIn => 'Signing in';

  @override
  String get loginSignInAgain => 'Sign in again';

  @override
  String get loginGoToRegister => 'Don\'t have an account? Register';

  @override
  String get loginSwitchLanguageTooltip => 'Switch language';

  @override
  String loginCodeExpiresIn(String time) {
    return 'Code expires in $time';
  }

  @override
  String get registerTitle => 'Register Driver';

  @override
  String get registerHeading => 'Driver Account Registration';

  @override
  String get registerSectionAccount => 'Account details';

  @override
  String get registerSectionVehicle => 'Vehicle details';

  @override
  String get registerVehiclePresetsLabel => 'Quick vehicle preset';

  @override
  String get registerPresetMotorcycle => 'Motorcycle · 20 kg';

  @override
  String get registerPresetCar => 'Car · 150 kg';

  @override
  String get registerPresetVan => 'Van · 800 kg';

  @override
  String get registerPasswordRuleMin => 'At least 12 characters';

  @override
  String get registerPasswordRuleMax => 'At most 72 bytes';

  @override
  String get registerPasswordRuleMet => 'met';

  @override
  String get registerPasswordRuleUnmet => 'not met';

  @override
  String get registerFullNameLabel => 'Full Name';

  @override
  String get registerPhoneLabel => 'Phone Number';

  @override
  String get registerPhoneHelper => '8 to 15 digits, optionally after a +';

  @override
  String get registerPasswordHelper =>
      '12 characters or more, at most 72 bytes';

  @override
  String get registerVehiclePlateLabel => 'Vehicle Plate (e.g. B 1234 XYZ)';

  @override
  String get registerCapacityLabel => 'Vehicle Capacity (kg)';

  @override
  String get registerCapacityHelper => '1 to 5000';

  @override
  String get registerSubmitButton => 'Submit Registration';

  @override
  String get registerSubmittingSemantics => 'Submitting registration';

  @override
  String get registerBackToLogin => 'Back to Login';

  @override
  String get registerSubmittedSuccess =>
      'Registration received. An administrator will approve your account.';

  @override
  String get pendingApprovalTitle => 'Pending Approval';

  @override
  String get pendingApprovalHeading =>
      'Your account is awaiting admin approval';

  @override
  String get pendingApprovalBody =>
      'This courier account is not approved to drive, or its approval was withdrawn. You can go on duty once an administrator approves it.';

  @override
  String get pendingApprovalStillWaiting => 'Still waiting for approval.';

  @override
  String get pendingApprovalCheckingSemantics => 'Checking approval status';

  @override
  String get pendingApprovalCheckAgain => 'Check again';

  @override
  String get turnstileDialogTitle => 'Security Verification';

  @override
  String get turnstileChallengeSemantics => 'Security verification challenge';

  @override
  String get trackingTitle => 'Tracking';

  @override
  String get trackingMyCredentialTooltip => 'My credential';

  @override
  String get trackingSignOutTooltip => 'Sign out';

  @override
  String get trackingConnectingSemantics => 'Connecting to dispatch';

  @override
  String get trackingOfflineBanner => 'Offline — reconnecting…';

  @override
  String trackingAvailabilityLabel(String availability) {
    return 'Availability: $availability';
  }

  @override
  String get trackingOnDutyTitle => 'On duty';

  @override
  String get trackingOnDutySubtitleActive =>
      'Sharing live location for nearby dispatches';

  @override
  String get trackingOnDutySubtitleInactive =>
      'Turn on to receive delivery jobs';

  @override
  String get trackingLastPingEmpty => 'Last ping: —';

  @override
  String trackingLastPingValue(String latitude, String longitude) {
    return 'Last ping: $latitude, $longitude';
  }

  @override
  String get trackingOpenLocationSettings => 'Open settings to grant location';

  @override
  String get trackingActiveDeliveriesHeading => 'Active deliveries';

  @override
  String get trackingRecentDeliveriesHeading => 'Recent deliveries';

  @override
  String get trackingRefreshDeliveriesTooltip => 'Refresh deliveries';

  @override
  String get trackingLoadingDeliveriesSemantics => 'Loading deliveries';

  @override
  String get trackingNoDeliveries => 'No deliveries recorded yet.';

  @override
  String get navDuty => 'Duty';

  @override
  String get navHistory => 'History';

  @override
  String get navAccount => 'Account';

  @override
  String trackingOfflineQueueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count GPS fixes queued offline · syncing automatically',
      one: '1 GPS fix queued offline · syncing automatically',
    );
    return '$_temp0';
  }

  @override
  String get trackingShiftDeliveredLabel => 'Delivered';

  @override
  String get trackingShiftActiveLabel => 'Active';

  @override
  String get trackingShiftEarningsLabel => 'Recorded fees';

  @override
  String get trackingViewAllHistory => 'View all';

  @override
  String trackingDeliveredToast(String orderTitle) {
    return 'Delivery $orderTitle completed!';
  }

  @override
  String get confirmSignOutTitle => 'Sign out?';

  @override
  String get confirmSignOutBody =>
      'You will go off duty and stop receiving delivery dispatches until you sign in again.';

  @override
  String get confirmSignOutActiveWarning =>
      'You still have active deliveries in progress. Sign out only if you are switching devices.';

  @override
  String get confirmOffDutyTitle => 'Go off duty?';

  @override
  String get confirmOffDutyActiveBody =>
      'You still have active deliveries assigned. Going off duty pauses location sharing for new dispatches.';

  @override
  String get confirmOffDutyAction => 'Go off duty';

  @override
  String get confirmAbortProofTitle => 'Cancel proof generation?';

  @override
  String get confirmAbortProofBody =>
      'Your zero-knowledge proof is still being calculated. Leaving now discards this progress.';

  @override
  String get confirmAbortProofAction => 'Leave';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterDelivered => 'Delivered';

  @override
  String get historyFilterCancelled => 'Cancelled';

  @override
  String get historyLoadMore => 'Load more deliveries';

  @override
  String get historyEmptyFiltered => 'No deliveries match this filter.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSectionProfile => 'Courier profile';

  @override
  String get accountSectionVehicle => 'Fleet vehicle';

  @override
  String get accountSectionPreferences => 'App preferences';

  @override
  String get accountSectionSystem => 'System & security';

  @override
  String get accountFieldEmail => 'Email';

  @override
  String get accountFieldTwoFactor => 'Two-factor auth';

  @override
  String get accountTwoFactorEnabled => 'Enabled';

  @override
  String get accountTwoFactorDisabled => 'Not enabled';

  @override
  String get accountFieldVehiclePlate => 'Vehicle plate';

  @override
  String get accountFieldCapacity => 'Capacity';

  @override
  String get accountFieldStanding => 'Fleet status';

  @override
  String get accountStandingApproved => 'Verified';

  @override
  String get accountPreferenceTheme => 'Appearance';

  @override
  String get accountThemeSystem => 'System';

  @override
  String get accountThemeLight => 'Light';

  @override
  String get accountThemeDark => 'Dark';

  @override
  String get accountPreferenceLanguage => 'Language';

  @override
  String get accountLanguageSystem => 'Auto';

  @override
  String get accountLanguageEn => 'EN';

  @override
  String get accountLanguageId => 'ID';

  @override
  String get accountCredentialTileTitle => 'Verified fleet credential';

  @override
  String get accountCredentialTileSubtitle =>
      'Share delivery history privately with zero-knowledge proof';

  @override
  String get accountPermissionsTileTitle => 'Location & app settings';

  @override
  String get accountPermissionsTileSubtitle =>
      'Manage background GPS and notification permissions';

  @override
  String get accountAppVersionLabel => 'App version';

  @override
  String get accountSignOutButton => 'Sign out';

  @override
  String get orderSlideToPickup => 'Slide to mark picked up';

  @override
  String get orderSlideToDeliver => 'Slide to mark delivered';

  @override
  String get orderCopyTooltip => 'Copy';

  @override
  String get orderCopiedToast => 'Copied to clipboard';

  @override
  String get orderPodViewPhoto => 'Preview photo';

  @override
  String get orderPodRetakePhoto => 'Retake';

  @override
  String get orderPodPreviewPhotoTitle => 'Parcel photo';

  @override
  String get orderPodPhotoPreviewUnavailable =>
      'Photo is archived securely on the server. Preview is unavailable.';

  @override
  String get orderFieldAssignedAt => 'Assigned';

  @override
  String get orderFieldDeliveredAt => 'Delivered';

  @override
  String get orderDeliveredReadOnlyBanner =>
      'Delivery completed. Proof of delivery is archived below.';

  @override
  String get orderSignatureArchivedSemantics => 'Archived recipient signature';

  @override
  String get accountLanguageEnglishFull => 'English';

  @override
  String get accountLanguageIndonesianFull => 'Indonesian';

  @override
  String get presentTorchOnTooltip => 'Turn on flashlight';

  @override
  String get presentTorchOffTooltip => 'Turn off flashlight';

  @override
  String orderJobTitleFallback(int orderId) {
    return 'Job #$orderId';
  }

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusAssigned => 'Assigned';

  @override
  String get orderStatusPickedUp => 'Picked up';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get connectionStatusConnected => 'Connected';

  @override
  String get connectionStatusConnecting => 'Connecting…';

  @override
  String get connectionStatusReconnecting => 'Reconnecting…';

  @override
  String get connectionStatusDisconnected => 'Disconnected';

  @override
  String get availabilityOnline => 'Online';

  @override
  String get availabilityBusy => 'Busy';

  @override
  String get availabilityOffline => 'Offline';

  @override
  String get serviceTierInstant => 'Instant';

  @override
  String get serviceTierSameDay => 'Same Day';

  @override
  String get serviceTierRegular => 'Regular';

  @override
  String get serviceTierCargo => 'Cargo';

  @override
  String get orderCancelledTitle => 'Order cancelled';

  @override
  String get orderUnassignedTitle => 'Dispatch has taken this job off you';

  @override
  String get orderNoLongerActiveTitle => 'This job is no longer active for you';

  @override
  String get orderDetailsHeading => 'Delivery details';

  @override
  String get orderStageDispatch => 'Dispatch';

  @override
  String get orderStageTransit => 'Transit';

  @override
  String get orderStageComplete => 'Complete';

  @override
  String orderStageCompletedSemantics(String stage) {
    return '$stage, completed';
  }

  @override
  String orderStageCurrentSemantics(String stage) {
    return '$stage, current step';
  }

  @override
  String orderStageUpcomingSemantics(String stage) {
    return '$stage, upcoming';
  }

  @override
  String get orderPodDoneBadge => 'Done';

  @override
  String get orderPodRequiredBadge => 'Required';

  @override
  String orderPodProgressCount(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String get orderPodTapToRetake => 'Tap to retake parcel photo';

  @override
  String get orderPodTapToCapture => 'Take a clear photo of the parcel';

  @override
  String get orderPodTapToResign => 'Tap to update recipient signature';

  @override
  String get orderPodTapToSign => 'Collect receiver confirmation';

  @override
  String get orderFieldStatus => 'Status';

  @override
  String get orderFieldWaybill => 'Waybill';

  @override
  String get orderFieldWeight => 'Weight';

  @override
  String orderWeightValue(num weightKg) {
    return '$weightKg kg';
  }

  @override
  String get orderFieldService => 'Service';

  @override
  String get orderFieldShippingFee => 'Shipping fee';

  @override
  String get orderPickupLabel => 'Pickup';

  @override
  String orderPickupStoreLabel(String storeName) {
    return 'Pickup · $storeName';
  }

  @override
  String get orderDropoffLabel => 'Dropoff';

  @override
  String orderDropoffRecipientLabel(String recipientName) {
    return 'Dropoff · $recipientName';
  }

  @override
  String get orderNavigateToPickupTooltip => 'Navigate to pickup';

  @override
  String get orderNavigateToDropoffTooltip => 'Navigate to drop-off';

  @override
  String get orderPodHeading => 'Proof of Delivery (POD)';

  @override
  String get orderPhotoUploading => 'Uploading Photo';

  @override
  String get orderPhotoAttached => 'Photo Attached';

  @override
  String get orderPhotoCapture => 'Capture Photo';

  @override
  String get orderSignatureSigned => 'Signed';

  @override
  String get orderSignatureAdd => 'Add Signature';

  @override
  String get orderPodRequirementHint =>
      'A photo of the parcel and the receiver\'s signature are both required.';

  @override
  String orderErrorPrefix(String message) {
    return 'Error: $message';
  }

  @override
  String get orderMarkingPickedUpSemantics => 'Marking as picked up';

  @override
  String get orderMarkPickedUpButton => 'Mark as Picked Up';

  @override
  String get orderSubmittingDeliverySemantics => 'Submitting delivery proof';

  @override
  String get orderMarkDeliveredButton => 'Mark as Delivered';

  @override
  String get signatureDialogTitle => 'Customer Signature';

  @override
  String get signatureTypedNameLabel => 'Recipient full name';

  @override
  String get signatureTypedNameHelper =>
      'Creates a signed receipt image for delivery proof';

  @override
  String get signatureDrawingSemanticsLabel =>
      'Recipient signature drawing area';

  @override
  String get signatureDrawingSemanticsHint =>
      'Draw the recipient signature inside the box, or choose Type name above.';

  @override
  String get signatureSwitchToDraw => 'Draw signature instead';

  @override
  String get signatureSwitchToTyped => 'Type recipient name instead';

  @override
  String get signatureValidationTypedMin =>
      'Enter the recipient name (at least 2 characters).';

  @override
  String get signatureValidationEmptyPad =>
      'Draw a signature or switch to typed confirmation.';

  @override
  String get signatureValidationCaptureFailed =>
      'Could not capture the signature. Try again.';

  @override
  String get signatureSavingSemantics => 'Saving signature';

  @override
  String get credentialTitle => 'My credential';

  @override
  String get credentialLoadingSemantics => 'Loading courier credential';

  @override
  String get credentialAbsentIntro =>
      'A credential lets you show a lender or an employer how much you have delivered and how you are rated, without sharing your account.';

  @override
  String get credentialAskingButton => 'Asking…';

  @override
  String get credentialGetButton => 'Get my credential';

  @override
  String get credentialFieldDeliveries => 'Deliveries';

  @override
  String get credentialFieldRating => 'Rating';

  @override
  String get credentialFieldDaysActive => 'Days active';

  @override
  String get credentialFieldAsOf => 'As of';

  @override
  String get credentialFieldStatus => 'Status';

  @override
  String get credentialStandingReady => 'Ready';

  @override
  String get credentialStandingPending => 'Being issued';

  @override
  String get credentialStandingSuperseded => 'Replaced by a newer one';

  @override
  String get credentialShowToVerifierButton => 'Show to a verifier';

  @override
  String get credentialUpdateTodayButton => 'Update with today’s numbers';

  @override
  String get credentialPrivacyBadge =>
      'Verified privately with zero-knowledge proof.';

  @override
  String get presentStepPrivacyBadge => 'Zero-knowledge verification';

  @override
  String get presentTitle => 'Show to a verifier';

  @override
  String get presentProvingSemantics => 'Generating zero-knowledge proof';

  @override
  String get presentProvingBody =>
      'Preparing your answer. This takes about a minute; keep the app open.';

  @override
  String get presentScanPrompt => 'Scan the code the verifier shows you.';

  @override
  String get presentManualLinkLabel => 'Verifier request link';

  @override
  String get presentManualLinkHint => 'kinetix-seal:present?v=1&…';

  @override
  String get presentCameraSemanticsLabel => 'QR code camera scanner';

  @override
  String get presentCameraSemanticsHint =>
      'Point the camera at the verifier QR code, or enter the request link manually below.';

  @override
  String presentCameraUnavailable(String errorCode) {
    return 'Camera unavailable ($errorCode). Use manual link entry below.';
  }

  @override
  String get presentSwitchToScan => 'Scan QR code instead';

  @override
  String get presentSwitchToManual => 'Paste verifier link instead';

  @override
  String get presentAskingIntro =>
      'The verifier will learn only that all of this is true of you:';

  @override
  String presentAskingAtLeast(String value) {
    return 'at least $value';
  }

  @override
  String get presentAskingNumbersAsOfLabel => 'Numbers as of';

  @override
  String presentAskingOrLater(String date) {
    return '$date or later';
  }

  @override
  String get presentAskingPrivacyNote =>
      'They will not see your name, your exact numbers or your account.';

  @override
  String get presentAskingConfirmButton => 'Show';

  @override
  String get presentAskingDeclineButton => 'Not now';

  @override
  String get presentAnsweringIntro =>
      'Let the verifier scan this, or send them the link. It is valid for an hour.';

  @override
  String get presentAnsweringSendLink => 'Send the link instead';

  @override
  String get presentQrSemanticsSingle => 'Verification QR code';

  @override
  String presentQrSemanticsFrame(int current, int total) {
    return 'Verification QR code, frame $current of $total';
  }

  @override
  String presentQrFrameCounter(int current, int total) {
    return 'Frame $current of $total';
  }

  @override
  String get presentQrPreviousFrameTooltip => 'Previous frame';

  @override
  String get presentQrNextFrameTooltip => 'Next frame';

  @override
  String get presentQrResumeButton => 'Resume';

  @override
  String get presentQrPauseButton => 'Pause';

  @override
  String get errorNetworkUnavailable =>
      'Network unavailable. Check your connection and try again.';

  @override
  String get errorRequestTimedOut => 'Request timed out. Try again shortly.';

  @override
  String get errorAuthSessionExpired => 'Session expired. Sign in again.';

  @override
  String get errorAuthInvalidCredentials =>
      'The email or password is not correct.';

  @override
  String get errorAuthFleetRefused =>
      'The fleet refused this session. Sign in again.';

  @override
  String get errorAuthOtherClient =>
      'This session was started by another app, so this one cannot renew it. Sign in again.';

  @override
  String get errorAuthRenewalLost =>
      'The connection dropped while the session was being renewed, so it cannot be renewed safely. Sign in again.';

  @override
  String get errorUntrustedClient =>
      'This copy of the app could not prove it is the genuine Kinetix courier app. Install it from Google Play or the App Store.';

  @override
  String get errorPendingApproval => 'Your account is waiting for approval.';

  @override
  String get errorRegistrationIncomplete =>
      'Your account has no vehicle yet. Finish registering to continue.';

  @override
  String get errorAdminAccount =>
      'This is an administrator account, and this app is for couriers. Sign in with a courier account.';

  @override
  String errorAppUpdateRequiredVersion(String minimumVersion) {
    return 'Version $minimumVersion or newer is required to continue.';
  }

  @override
  String get errorAppUpdateRequiredGeneric =>
      'Identity does not accept this version of the app.';

  @override
  String get errorBotChallengeRequired =>
      'Please complete the security check to continue.';

  @override
  String get errorBotChallengeFailed =>
      'Security verification failed. Please try again.';

  @override
  String get errorBotChallengeUnavailable =>
      'Security verification is unavailable in this build.';

  @override
  String errorSignInDelayed(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Too many sign-in attempts. Try again in $seconds seconds.',
      one: 'Too many sign-in attempts. Try again in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get errorChallengeSpent =>
      'This sign-in can no longer be completed. Enter your password again.';

  @override
  String get errorChallengeExhausted =>
      'Too many wrong codes for this sign-in. Enter your password again, then the current code.';

  @override
  String get errorPermissionDenied => 'Location permission denied.';

  @override
  String get errorPermissionDeniedForever =>
      'Location permission permanently denied.';

  @override
  String get errorPermissionServiceDisabled => 'Location services disabled.';

  @override
  String get errorPermissionUnavailable => 'Location is not available.';

  @override
  String get errorPodPhotoUploadFailed => 'The photo could not be uploaded.';

  @override
  String get errorPodCameraUnavailable =>
      'The camera could not be opened; check permissions.';

  @override
  String get errorPodPhotoNotJpeg =>
      'The camera did not return a JPEG photo; take it again.';

  @override
  String get errorPodSignatureInvalid =>
      'The signature could not be prepared; sign again.';

  @override
  String get errorRefusedCheckCredentials => 'Check the email and password.';

  @override
  String get errorRefusedWrongTwoFactorCode => 'That code is not valid.';

  @override
  String get errorRefusedInvalidTwoFactorFormat =>
      'Enter the six-digit code from your authenticator app.';

  @override
  String get errorRefusedCheckRegistration =>
      'Check the details and submit again.';

  @override
  String get errorRefusedEmailExists =>
      'An account with this email already exists.';

  @override
  String get errorRefusedInvalidDispatchFilter =>
      'The delivery filter was not accepted.';

  @override
  String get errorRefusedTooManyAttempts =>
      'Too many attempts. Wait a minute, then try again.';

  @override
  String get errorRefusedGeneric =>
      'The request was refused. Check your input and try again.';

  @override
  String get errorServiceUnavailableGeneric =>
      'Service is temporarily unavailable. Try again shortly.';

  @override
  String get errorServiceUnavailableFleet =>
      'The fleet could not be reached. Try again shortly.';

  @override
  String get errorServiceUnavailableSignIn =>
      'Signing in is not available right now. Try again shortly.';

  @override
  String get errorServiceUnavailableSecondFactor =>
      'The code could not be checked right now. Try again shortly.';

  @override
  String get errorServiceUnavailableRegistration =>
      'Registration did not finish. Submit the same details again; nothing will be duplicated.';

  @override
  String get errorServiceUnavailableDispatches =>
      'Recent deliveries could not be loaded right now. Try again shortly.';

  @override
  String get errorServiceUnavailableWallet =>
      'Wallet balance could not be reached right now. Try again shortly.';

  @override
  String get errorServiceUnavailableNoProof =>
      'This phone could not prove the app is genuine just now. Check the connection and try again.';

  @override
  String get errorServiceUnavailableProofUnverifiable =>
      'Identity could not check this app just now. Try again shortly.';

  @override
  String get errorUnreadableGeneric =>
      'The server answered in a form this app cannot read. Try again shortly.';

  @override
  String get errorUnreadableIdentity =>
      'Identity answered in a way this app cannot read. Try again shortly.';

  @override
  String get errorUnreadableIdentitySession =>
      'Identity accepted the sign-in, but its answer could not be read. Sign in again.';

  @override
  String get errorUnreadableIdentityRegistration =>
      'Registration finished, but its answer could not be read. Go back and sign in with the same email and password.';

  @override
  String get errorUnreadableFleet =>
      'The fleet answered in a way this app cannot read. Try again shortly.';

  @override
  String get errorUnreadableDispatches =>
      'The fleet answered with a delivery list this app cannot read.';

  @override
  String get errorUnreadableWallet =>
      'Payment answered with a wallet balance this app cannot read.';

  @override
  String get errorUnreadableSeal =>
      'Seal answered in a form this app cannot read.';

  @override
  String get errorValidationEmailAndPasswordRequired =>
      'Email and password are required.';

  @override
  String get errorValidationPasswordRequired =>
      'Enter your current account password.';

  @override
  String get errorRefusedWrongPassword =>
      'Your current password is not correct.';

  @override
  String get errorRefusedTwoFactorCodeReused =>
      'That code has already been used. Wait for the next 6-digit code and try again.';

  @override
  String get errorRefusedTwoFactorAlreadyEnabled =>
      'Two-factor authentication is already enabled on this account.';

  @override
  String get errorRefusedTwoFactorNotEnabled =>
      'Two-factor authentication is not enabled on this account.';

  @override
  String get errorRefusedTwoFactorSetupRequired =>
      'Generate a new authenticator key before activating two-factor authentication.';

  @override
  String get walletSectionLabel => 'Courier wallet';

  @override
  String get walletAvailableLabel => 'Available balance';

  @override
  String get walletPendingLabel => 'Pending settlement';

  @override
  String get walletHiddenMask => '••••••••';

  @override
  String get walletHideBalanceTooltip => 'Hide balance';

  @override
  String get walletShowBalanceTooltip => 'Show balance';

  @override
  String get walletBalanceHiddenSemantics => 'Wallet balance hidden';

  @override
  String get walletRetryAction => 'Retry';

  @override
  String get walletLoadingSemantics => 'Loading wallet balance';

  @override
  String get accountManageTwoFactorButton => 'Manage 2FA';

  @override
  String get accountLoadingSemantics => 'Loading courier account details';

  @override
  String copyFieldTooltip(String field) {
    return 'Copy $field';
  }

  @override
  String get twoFactorSettingsTitle => 'Two-factor security';

  @override
  String get twoFactorStatusHeading => 'Authenticator app';

  @override
  String get twoFactorStartHeading => 'Verify password to begin';

  @override
  String get twoFactorStartHint =>
      'Confirm your current password to generate a new authenticator setup key.';

  @override
  String get twoFactorKeyReadyAnnouncement =>
      'Authenticator key ready. Scan the QR code or copy the manual setup key, then enter the 6-digit code below.';

  @override
  String get twoFactorEnabledSummary =>
      'Your courier account requires a 6-digit authenticator code whenever you sign in.';

  @override
  String get twoFactorDisabledSummary =>
      'Protect your account and wallet with a 6-digit code from an authenticator app.';

  @override
  String get twoFactorOtherSessionsNotice =>
      'Changing two-factor authentication signs out all other devices while keeping this phone signed in.';

  @override
  String get twoFactorCurrentPasswordLabel => 'Current password';

  @override
  String get twoFactorCodeInputLabel => '6-digit authenticator code';

  @override
  String get twoFactorGenerateKeyButton => 'Generate authenticator key';

  @override
  String get twoFactorGeneratingSemantics => 'Generating authenticator key';

  @override
  String get twoFactorScanHeading => '1. Scan with authenticator app';

  @override
  String get twoFactorScanInstruction =>
      'Scan this QR code or copy the setup key below into your authenticator app.';

  @override
  String get twoFactorManualKeyLabel => 'Manual setup key';

  @override
  String get twoFactorQrSemanticsLabel => 'Two-factor authentication QR code';

  @override
  String get twoFactorVerifyHeading => '2. Enter code to activate';

  @override
  String get twoFactorEnableButton => 'Enable two-factor';

  @override
  String get twoFactorEnablingSemantics => 'Enabling two-factor authentication';

  @override
  String get twoFactorDisableHeading => 'Disable two-factor authentication';

  @override
  String get twoFactorDisableHint =>
      'Confirm your password and a current 6-digit code to turn off two-factor protection.';

  @override
  String get twoFactorDisableButton => 'Disable two-factor';

  @override
  String get twoFactorDisablingSemantics =>
      'Disabling two-factor authentication';

  @override
  String get twoFactorStartOverButton => 'Start over';

  @override
  String get twoFactorEnabledFeedback =>
      'Two-factor authentication is now enabled. Other signed-in devices have been signed out.';

  @override
  String get twoFactorDisabledFeedback =>
      'Two-factor authentication has been disabled. Other signed-in devices have been signed out.';

  @override
  String get signatureModeDrawLabel => 'Draw';

  @override
  String get signatureModeTypeLabel => 'Type name';

  @override
  String get signatureDrawPrompt => 'Sign above this line';

  @override
  String get signatureRotateHint =>
      'Rotate phone sideways for more signing space';

  @override
  String get signatureSaveButton => 'Save signature';

  @override
  String get errorValidationTwoFactorSixDigits =>
      'Enter the six-digit code from your authenticator app.';

  @override
  String get errorValidationTwoFactorExpired =>
      'The sign-in request expired. Sign in again.';

  @override
  String get errorValidationAllFieldsRequired => 'All fields are required.';

  @override
  String get errorValidationInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorValidationFullNameLength =>
      'Enter your full name, 2 to 120 characters.';

  @override
  String get errorValidationInvalidPhone =>
      'The phone number must be 8 to 15 digits, optionally after a +.';

  @override
  String get errorValidationVehiclePlateTooLong =>
      'The vehicle plate can be at most 20 characters.';

  @override
  String get errorValidationCapacityOutOfRange =>
      'Capacity must be a whole number of kilograms from 1 to 5000.';

  @override
  String get errorValidationPasswordTooShort =>
      'Password must be at least 12 characters.';

  @override
  String get errorValidationPasswordTooLongBytes =>
      'Password must be at most 72 bytes; accented letters and emoji take more than one.';

  @override
  String get errorChannelAheadOfServerClock =>
      'Positions kept while offline were refused because the phone clock is ahead. Set the date and time automatically.';

  @override
  String get errorChannelForbidden => 'That job belongs to another courier.';

  @override
  String get errorChannelInvalidOrderId => 'The job number was not accepted.';

  @override
  String get errorChannelInvalidPhotoHash =>
      'The photo could not be prepared; take it again.';

  @override
  String get errorChannelInvalidProof =>
      'The photo could not be verified; take it again.';

  @override
  String get errorChannelInvalidStatus => 'That availability is not accepted.';

  @override
  String get errorChannelInvalidTelemetry =>
      'Your position was refused. Check that the phone\'s date and time are set automatically.';

  @override
  String get errorChannelInvalidTransition =>
      'This job cannot move to that step now.';

  @override
  String get errorChannelNoActiveJob =>
      'You can only be busy while carrying a job.';

  @override
  String get errorChannelNotFound => 'That job no longer exists.';

  @override
  String get errorChannelProofUnverifiable =>
      'The photo could not be checked just now. Try again in a moment.';

  @override
  String get errorChannelRateLimited =>
      'Too many updates were sent; slowing down.';

  @override
  String get errorChannelSignatureRequired =>
      'The receiver\'s signature is required.';

  @override
  String get errorChannelUnlinked =>
      'This account is not linked to a courier in the fleet.';

  @override
  String errorChannelUnknown(String reason) {
    return 'Dispatch could not complete that action ($reason).';
  }

  @override
  String get errorCredentialNoDeliveries =>
      'A credential needs at least one delivered job.';

  @override
  String get errorCredentialIssuedToday =>
      'A credential was already issued today on another phone. Try again tomorrow.';

  @override
  String get errorCredentialFactsUnavailable =>
      'Your deliveries and ratings are being updated. Try again in a minute.';

  @override
  String get errorCredentialCourierRequired =>
      'Only a courier account holds a courier credential.';

  @override
  String get errorCredentialRegistryUnavailable =>
      'Credentials cannot be checked now. Try again later.';

  @override
  String get errorCredentialNotIssuedYet =>
      'Your credential is still being issued. It is usually ready within a minute.';

  @override
  String get errorCredentialNoCredential => 'Ask for your credential first.';

  @override
  String get errorCredentialNotARequest =>
      'That code is not a request to show a credential.';

  @override
  String get errorCredentialOtherRegistry =>
      'That request is for credentials this app does not hold. Ask the verifier for a new code.';

  @override
  String get errorCredentialUnknownPredicate =>
      'That request asks for something this phone does not know yet. Open the credential screen to update it, then scan again.';

  @override
  String get errorCredentialInsecureAnswer =>
      'That request does not say where to send the answer safely.';

  @override
  String get errorCredentialHolderFailed =>
      'The credential could not be shown. Try again.';

  @override
  String get errorCredentialStorageFailed =>
      'This phone could not keep what seal sent. Open the credential screen again.';

  @override
  String errorCredentialUnknown(String reason) {
    return 'Credential error ($reason).';
  }

  @override
  String get errorRefusedNotificationDeviceRejected =>
      'This device could not be linked for push alerts. Try syncing again later.';

  @override
  String get errorRefusedNotificationVerificationFailed =>
      'Device ownership verification did not match. Sync again to request a new check.';

  @override
  String get errorRefusedNotificationRateLimited =>
      'Push verification was requested recently. Wait a moment before syncing again.';

  @override
  String get errorServiceUnavailableNotifications =>
      'Notification service is temporarily unreachable. Try again shortly.';

  @override
  String get errorUnreadableNotifications =>
      'Unexpected response from notification service. Try again.';

  @override
  String get accountNotificationsTileTitle => 'Push notifications';

  @override
  String get accountNotificationsTileSubtitle =>
      'Dispatch alerts, call wake-ups, and device status';

  @override
  String get accountNotificationsBadgeOn => 'Active';

  @override
  String get accountNotificationsBadgeVerifying => 'Verifying';

  @override
  String get accountNotificationsBadgeNeedsSync => 'Needs sync';

  @override
  String get accountNotificationsBadgeOff => 'Off';

  @override
  String get notificationPromptTitle => 'Enable dispatch & call alerts';

  @override
  String get notificationPromptBody =>
      'Allow notifications so new delivery jobs and voice calls wake this phone while the app is in the background.';

  @override
  String get notificationPromptEnableAction => 'Enable alerts';

  @override
  String get notificationPromptSettingsAction => 'Open settings';

  @override
  String get notificationPromptDismissTooltip =>
      'Dismiss notification reminder';

  @override
  String get notificationSettingsTitle => 'Push notifications';

  @override
  String get notificationPermissionCardTitle => 'Alert permission';

  @override
  String get notificationPermissionBadgeOn => 'Allowed';

  @override
  String get notificationPermissionBadgeOff => 'Off';

  @override
  String get notificationPermissionBadgeBlocked => 'Blocked';

  @override
  String get notificationPermissionGrantedBody =>
      'This phone can deliver dispatch assignments and incoming voice calls while Kinetix Courier runs in the background.';

  @override
  String get notificationPermissionPromptBody =>
      'Turn on notifications to receive urgent delivery assignments and incoming buyer or merchant calls.';

  @override
  String get notificationPermissionDeniedBody =>
      'Notifications are currently disabled. Enable them so you do not miss assigned deliveries.';

  @override
  String get notificationPermissionBlockedBody =>
      'Notification permission is blocked in system settings. Open system settings to allow Kinetix Courier alerts.';

  @override
  String get notificationAllowAction => 'Enable notifications';

  @override
  String get notificationRequestingPermissionSemantics =>
      'Requesting notification permission';

  @override
  String get notificationOpenSystemSettingsAction => 'Open system settings';

  @override
  String get notificationDeviceCardTitle => 'Device registration';

  @override
  String get notificationDeviceBadgeRegistered => 'Verified';

  @override
  String get notificationDeviceBadgeVerifying => 'Verifying';

  @override
  String get notificationDeviceBadgeRateLimited => 'Cooling down';

  @override
  String get notificationDeviceBadgeRejected => 'Rejected';

  @override
  String get notificationDeviceBadgeUnavailable => 'Unavailable';

  @override
  String get notificationDeviceBadgeUnregistered => 'Not registered';

  @override
  String get notificationMetaPlatform => 'Platform';

  @override
  String get notificationMetaToken => 'Device token';

  @override
  String get notificationMetaOwnership => 'Ownership';

  @override
  String get notificationTokenUnavailable => 'Not issued yet';

  @override
  String get notificationOwnershipVerified => 'Verified for this courier';

  @override
  String get notificationOwnershipPending => 'Waiting for silent check';

  @override
  String get notificationOwnershipRateLimited => 'Waiting for retry window';

  @override
  String get notificationOwnershipRejected => 'Rejected by push service';

  @override
  String get notificationOwnershipUnregistered => 'Not linked yet';

  @override
  String get notificationSyncDeviceAction => 'Sync push device';

  @override
  String get notificationSyncingSemantics => 'Syncing push device registration';

  @override
  String get notificationSyncSucceededNotice =>
      'Push device registration synced.';

  @override
  String get notificationChannelsCardTitle => 'Alert channels';

  @override
  String get notificationChannelDispatchName => 'Dispatch & order alerts';

  @override
  String get notificationChannelDispatchDesc =>
      'High-priority alerts for new delivery assignments and route updates.';

  @override
  String get notificationChannelCallsName => 'Incoming voice calls';

  @override
  String get notificationChannelCallsDesc =>
      'Urgent wake-up alerts when a buyer or merchant calls on an active order.';

  @override
  String get notificationChannelGeneralName => 'General updates';

  @override
  String get notificationChannelGeneralDesc =>
      'Account, verification, and operational status notices.';

  @override
  String get notificationSignOutFooter =>
      'Signing out automatically unlinks this handset so another courier will not receive your alerts.';

  @override
  String get navChats => 'Chats';

  @override
  String get chatInboxTitle => 'Messages';

  @override
  String get chatInboxConversationsHeading => 'Active conversations';

  @override
  String get chatInboxRefreshTooltip => 'Refresh conversations';

  @override
  String get chatInboxEmptyTitle => 'No conversations yet';

  @override
  String get chatInboxEmptyBody =>
      'Start a chat with a merchant or buyer from an active delivery to coordinate pickup and dropoff.';

  @override
  String get chatInboxRetryAction => 'Retry';

  @override
  String get chatInboxLoadingSemantics => 'Loading conversations';

  @override
  String chatInboxConversationSemantics(
    String counterpart,
    String status,
    String unreadSummary,
    String preview,
  ) {
    return '$counterpart, $status, $unreadSummary, $preview';
  }

  @override
  String chatConnectionStatusSemantics(String status) {
    return 'Chat connection: $status';
  }

  @override
  String get chatSenderYou => 'You';

  @override
  String get chatMessageRetryTapHint => 'retry sending message';

  @override
  String chatNewMessageAnnouncement(String sender, String body) {
    return 'New message from $sender: $body';
  }

  @override
  String chatUnreadCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
      zero: 'No unread messages',
    );
    return '$_temp0';
  }

  @override
  String get chatNoMessagesYetPreview => 'Open thread to start chatting';

  @override
  String chatOrderTag(String orderNumber) {
    return 'Order $orderNumber';
  }

  @override
  String get chatCounterpartDefaultMerchant => 'Merchant';

  @override
  String get chatCounterpartDefaultBuyer => 'Buyer';

  @override
  String chatCounterpartFallback(String shortId) {
    return 'Participant $shortId';
  }

  @override
  String get chatStatusLive => 'Live';

  @override
  String get chatStatusConnecting => 'Connecting';

  @override
  String get chatStatusReconnecting => 'Reconnecting';

  @override
  String get chatStatusOffline => 'Offline';

  @override
  String get chatPresenceOnline => 'Online';

  @override
  String get chatPresenceOffline => 'Offline';

  @override
  String get chatThreadEmptyTitle => 'No messages in this thread';

  @override
  String get chatThreadEmptyBody =>
      'Send a quick note about arrival time, gate access, or dropoff instructions.';

  @override
  String get chatThreadLoadingSemantics => 'Loading messages';

  @override
  String get chatLoadEarlierAction => 'Load earlier messages';

  @override
  String get chatLoadingEarlierSemantics => 'Loading earlier messages';

  @override
  String get chatComposerHint => 'Write a message…';

  @override
  String get chatComposerSemantics => 'Message input';

  @override
  String get chatSendTooltip => 'Send message';

  @override
  String get chatMessageStatusSending => 'Sending';

  @override
  String get chatMessageStatusSent => 'Sent';

  @override
  String get chatMessageStatusRead => 'Read';

  @override
  String get chatMessageStatusFailed => 'Not sent · Tap to retry';

  @override
  String get chatMessageRetrySemantics =>
      'Message failed to send. Tap to retry.';

  @override
  String get chatConnectionNoticeReconnecting =>
      'Reconnecting to chat server. Messages will resume automatically.';

  @override
  String get chatConnectionNoticeOffline =>
      'Chat connection is offline. Messages cannot be sent right now.';

  @override
  String get orderContactHeading => 'Order messaging';

  @override
  String get orderChatMerchantButton => 'Chat merchant';

  @override
  String get orderChatBuyerButton => 'Chat buyer';

  @override
  String get orderOpeningChatSemantics => 'Opening conversation';

  @override
  String get errorRefusedChatConversationNotFound =>
      'That conversation could not be found or is no longer accessible.';

  @override
  String get errorRefusedChatUnknownPrincipal =>
      'The recipient account could not be found.';

  @override
  String get errorRefusedChatConversationWithSelf =>
      'You cannot start a conversation with your own account.';

  @override
  String get errorRefusedChatRateLimited =>
      'You are sending chat messages too fast. Please wait a moment and try again.';

  @override
  String get errorRefusedChatCommandRefused =>
      'The chat server could not process that action. Please try again.';

  @override
  String get errorServiceUnavailableChat =>
      'Chat service is temporarily unavailable. Please try again shortly.';

  @override
  String get errorUnreadableChat =>
      'Received an unexpected response from the chat service.';

  @override
  String get errorValidationChatMessageEmpty =>
      'Enter a message before sending.';

  @override
  String get errorValidationChatMessageTooLong =>
      'Message exceeds the 4,000-byte limit.';

  @override
  String get errorValidationChatMessageInvalidChars =>
      'Message contains unsupported control characters.';

  @override
  String get errorValidationChatConversationInvalid =>
      'Conversation details are invalid. Refresh and try again.';
}
