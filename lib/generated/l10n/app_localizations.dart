import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kinetix Courier'**
  String get appTitle;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @commonPullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get commonPullToRefresh;

  /// No description provided for @commonReleaseToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Release to refresh'**
  String get commonReleaseToRefresh;

  /// No description provided for @commonRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Refreshing…'**
  String get commonRefreshing;

  /// No description provided for @configErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This build cannot start'**
  String get configErrorTitle;

  /// No description provided for @configErrorBody.
  ///
  /// In en, this message translates to:
  /// **'The app was built without settings it needs to reach the Kinetix edge and prove it is genuine, so it does not start.'**
  String get configErrorBody;

  /// No description provided for @splashLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Starting Kinetix Courier'**
  String get splashLoadingSemantics;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredHeading.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get updateRequiredHeading;

  /// No description provided for @updateRequiredBodyVersion.
  ///
  /// In en, this message translates to:
  /// **'Kinetix Courier version {minimumVersion} or newer is required. Install the latest version from Google Play or the App Store, then open it again.'**
  String updateRequiredBodyVersion(String minimumVersion);

  /// No description provided for @updateRequiredBodyGeneric.
  ///
  /// In en, this message translates to:
  /// **'Kinetix no longer accepts this version of Kinetix Courier. Install the latest version from Google Play or the App Store, then open it again.'**
  String get updateRequiredBodyGeneric;

  /// No description provided for @updateRequiredOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open store'**
  String get updateRequiredOpenStore;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver Login'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to connect to dispatch and receive deliveries.'**
  String get loginSubtitle;

  /// No description provided for @loginTwoFactorPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code from your authenticator app.'**
  String get loginTwoFactorPrompt;

  /// No description provided for @loginAuthCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Authentication code'**
  String get loginAuthCodeLabel;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginSubmitVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get loginSubmitVerify;

  /// No description provided for @loginSubmitLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginSubmitLogIn;

  /// No description provided for @loginLoadingVerify.
  ///
  /// In en, this message translates to:
  /// **'Verifying code'**
  String get loginLoadingVerify;

  /// No description provided for @loginLoadingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in'**
  String get loginLoadingSignIn;

  /// No description provided for @loginSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get loginSignInAgain;

  /// No description provided for @loginGoToRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get loginGoToRegister;

  /// No description provided for @loginSwitchLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get loginSwitchLanguageTooltip;

  /// No description provided for @loginCodeExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Code expires in {time}'**
  String loginCodeExpiresIn(String time);

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Driver'**
  String get registerTitle;

  /// No description provided for @registerHeading.
  ///
  /// In en, this message translates to:
  /// **'Driver Account Registration'**
  String get registerHeading;

  /// No description provided for @registerSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get registerSectionAccount;

  /// No description provided for @registerSectionVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get registerSectionVehicle;

  /// No description provided for @registerVehiclePresetsLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick vehicle preset'**
  String get registerVehiclePresetsLabel;

  /// No description provided for @registerPresetMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle · 20 kg'**
  String get registerPresetMotorcycle;

  /// No description provided for @registerPresetCar.
  ///
  /// In en, this message translates to:
  /// **'Car · 150 kg'**
  String get registerPresetCar;

  /// No description provided for @registerPresetVan.
  ///
  /// In en, this message translates to:
  /// **'Van · 800 kg'**
  String get registerPresetVan;

  /// No description provided for @registerPasswordRuleMin.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters'**
  String get registerPasswordRuleMin;

  /// No description provided for @registerPasswordRuleMax.
  ///
  /// In en, this message translates to:
  /// **'At most 72 bytes'**
  String get registerPasswordRuleMax;

  /// No description provided for @registerPasswordRuleMet.
  ///
  /// In en, this message translates to:
  /// **'met'**
  String get registerPasswordRuleMet;

  /// No description provided for @registerPasswordRuleUnmet.
  ///
  /// In en, this message translates to:
  /// **'not met'**
  String get registerPasswordRuleUnmet;

  /// No description provided for @registerFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get registerFullNameLabel;

  /// No description provided for @registerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get registerPhoneLabel;

  /// No description provided for @registerPhoneHelper.
  ///
  /// In en, this message translates to:
  /// **'8 to 15 digits, optionally after a +'**
  String get registerPhoneHelper;

  /// No description provided for @registerPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'12 characters or more, at most 72 bytes'**
  String get registerPasswordHelper;

  /// No description provided for @registerVehiclePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Plate (e.g. B 1234 XYZ)'**
  String get registerVehiclePlateLabel;

  /// No description provided for @registerCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Capacity (kg)'**
  String get registerCapacityLabel;

  /// No description provided for @registerCapacityHelper.
  ///
  /// In en, this message translates to:
  /// **'1 to 5000'**
  String get registerCapacityHelper;

  /// No description provided for @registerSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit Registration'**
  String get registerSubmitButton;

  /// No description provided for @registerSubmittingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Submitting registration'**
  String get registerSubmittingSemantics;

  /// No description provided for @registerBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get registerBackToLogin;

  /// No description provided for @registerSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration received. An administrator will approve your account.'**
  String get registerSubmittedSuccess;

  /// No description provided for @pendingApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApprovalTitle;

  /// No description provided for @pendingApprovalHeading.
  ///
  /// In en, this message translates to:
  /// **'Your account is awaiting admin approval'**
  String get pendingApprovalHeading;

  /// No description provided for @pendingApprovalBody.
  ///
  /// In en, this message translates to:
  /// **'This courier account is not approved to drive, or its approval was withdrawn. You can go on duty once an administrator approves it.'**
  String get pendingApprovalBody;

  /// No description provided for @pendingApprovalStillWaiting.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for approval.'**
  String get pendingApprovalStillWaiting;

  /// No description provided for @pendingApprovalCheckingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Checking approval status'**
  String get pendingApprovalCheckingSemantics;

  /// No description provided for @pendingApprovalCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get pendingApprovalCheckAgain;

  /// No description provided for @turnstileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Verification'**
  String get turnstileDialogTitle;

  /// No description provided for @turnstileChallengeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Security verification challenge'**
  String get turnstileChallengeSemantics;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get trackingTitle;

  /// No description provided for @trackingMyCredentialTooltip.
  ///
  /// In en, this message translates to:
  /// **'My credential'**
  String get trackingMyCredentialTooltip;

  /// No description provided for @trackingSignOutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get trackingSignOutTooltip;

  /// No description provided for @trackingConnectingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Connecting to dispatch'**
  String get trackingConnectingSemantics;

  /// No description provided for @trackingOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — reconnecting…'**
  String get trackingOfflineBanner;

  /// No description provided for @trackingAvailabilityLabel.
  ///
  /// In en, this message translates to:
  /// **'Availability: {availability}'**
  String trackingAvailabilityLabel(String availability);

  /// No description provided for @trackingOnDutyTitle.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get trackingOnDutyTitle;

  /// No description provided for @trackingOnDutySubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Sharing live location for nearby dispatches'**
  String get trackingOnDutySubtitleActive;

  /// No description provided for @trackingOnDutySubtitleInactive.
  ///
  /// In en, this message translates to:
  /// **'Turn on to receive delivery jobs'**
  String get trackingOnDutySubtitleInactive;

  /// No description provided for @trackingLastPingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Last ping: —'**
  String get trackingLastPingEmpty;

  /// No description provided for @trackingLastPingValue.
  ///
  /// In en, this message translates to:
  /// **'Last ping: {latitude}, {longitude}'**
  String trackingLastPingValue(String latitude, String longitude);

  /// No description provided for @trackingOpenLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings to grant location'**
  String get trackingOpenLocationSettings;

  /// No description provided for @trackingActiveDeliveriesHeading.
  ///
  /// In en, this message translates to:
  /// **'Active deliveries'**
  String get trackingActiveDeliveriesHeading;

  /// No description provided for @trackingRecentDeliveriesHeading.
  ///
  /// In en, this message translates to:
  /// **'Recent deliveries'**
  String get trackingRecentDeliveriesHeading;

  /// No description provided for @trackingRefreshDeliveriesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh deliveries'**
  String get trackingRefreshDeliveriesTooltip;

  /// No description provided for @trackingLoadingDeliveriesSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading deliveries'**
  String get trackingLoadingDeliveriesSemantics;

  /// No description provided for @trackingNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No deliveries recorded yet.'**
  String get trackingNoDeliveries;

  /// No description provided for @navDuty.
  ///
  /// In en, this message translates to:
  /// **'Duty'**
  String get navDuty;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @trackingOfflineQueueBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 GPS fix queued offline · syncing automatically} other{{count} GPS fixes queued offline · syncing automatically}}'**
  String trackingOfflineQueueBanner(int count);

  /// No description provided for @trackingShiftDeliveredLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get trackingShiftDeliveredLabel;

  /// No description provided for @trackingShiftActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get trackingShiftActiveLabel;

  /// No description provided for @trackingShiftEarningsLabel.
  ///
  /// In en, this message translates to:
  /// **'Recorded fees'**
  String get trackingShiftEarningsLabel;

  /// No description provided for @trackingViewAllHistory.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get trackingViewAllHistory;

  /// No description provided for @trackingDeliveredToast.
  ///
  /// In en, this message translates to:
  /// **'Delivery {orderTitle} completed!'**
  String trackingDeliveredToast(String orderTitle);

  /// No description provided for @confirmSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get confirmSignOutTitle;

  /// No description provided for @confirmSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will go off duty and stop receiving delivery dispatches until you sign in again.'**
  String get confirmSignOutBody;

  /// No description provided for @confirmSignOutActiveWarning.
  ///
  /// In en, this message translates to:
  /// **'You still have active deliveries in progress. Sign out only if you are switching devices.'**
  String get confirmSignOutActiveWarning;

  /// No description provided for @confirmOffDutyTitle.
  ///
  /// In en, this message translates to:
  /// **'Go off duty?'**
  String get confirmOffDutyTitle;

  /// No description provided for @confirmOffDutyActiveBody.
  ///
  /// In en, this message translates to:
  /// **'You still have active deliveries assigned. Going off duty pauses location sharing for new dispatches.'**
  String get confirmOffDutyActiveBody;

  /// No description provided for @confirmOffDutyAction.
  ///
  /// In en, this message translates to:
  /// **'Go off duty'**
  String get confirmOffDutyAction;

  /// No description provided for @confirmAbortProofTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel proof generation?'**
  String get confirmAbortProofTitle;

  /// No description provided for @confirmAbortProofBody.
  ///
  /// In en, this message translates to:
  /// **'Your zero-knowledge proof is still being calculated. Leaving now discards this progress.'**
  String get confirmAbortProofBody;

  /// No description provided for @confirmAbortProofAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get confirmAbortProofAction;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyFilterDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get historyFilterDelivered;

  /// No description provided for @historyFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get historyFilterCancelled;

  /// No description provided for @historyLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more deliveries'**
  String get historyLoadMore;

  /// No description provided for @historyEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No deliveries match this filter.'**
  String get historyEmptyFiltered;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountSectionProfile.
  ///
  /// In en, this message translates to:
  /// **'Courier profile'**
  String get accountSectionProfile;

  /// No description provided for @accountSectionVehicle.
  ///
  /// In en, this message translates to:
  /// **'Fleet vehicle'**
  String get accountSectionVehicle;

  /// No description provided for @accountSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'App preferences'**
  String get accountSectionPreferences;

  /// No description provided for @accountSectionSystem.
  ///
  /// In en, this message translates to:
  /// **'System & security'**
  String get accountSectionSystem;

  /// No description provided for @accountFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountFieldEmail;

  /// No description provided for @accountFieldTwoFactor.
  ///
  /// In en, this message translates to:
  /// **'Two-factor auth'**
  String get accountFieldTwoFactor;

  /// No description provided for @accountTwoFactorEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get accountTwoFactorEnabled;

  /// No description provided for @accountTwoFactorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Not enabled'**
  String get accountTwoFactorDisabled;

  /// No description provided for @accountFieldVehiclePlate.
  ///
  /// In en, this message translates to:
  /// **'Vehicle plate'**
  String get accountFieldVehiclePlate;

  /// No description provided for @accountFieldCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get accountFieldCapacity;

  /// No description provided for @accountFieldStanding.
  ///
  /// In en, this message translates to:
  /// **'Fleet status'**
  String get accountFieldStanding;

  /// No description provided for @accountStandingApproved.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get accountStandingApproved;

  /// No description provided for @accountPreferenceTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get accountPreferenceTheme;

  /// No description provided for @accountThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get accountThemeSystem;

  /// No description provided for @accountThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get accountThemeLight;

  /// No description provided for @accountThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get accountThemeDark;

  /// No description provided for @accountPreferenceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get accountPreferenceLanguage;

  /// No description provided for @accountLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get accountLanguageSystem;

  /// No description provided for @accountLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get accountLanguageEn;

  /// No description provided for @accountLanguageId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get accountLanguageId;

  /// No description provided for @accountCredentialTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified fleet credential'**
  String get accountCredentialTileTitle;

  /// No description provided for @accountCredentialTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share delivery history privately with zero-knowledge proof'**
  String get accountCredentialTileSubtitle;

  /// No description provided for @accountPermissionsTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Location & app settings'**
  String get accountPermissionsTileTitle;

  /// No description provided for @accountPermissionsTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage background GPS and notification permissions'**
  String get accountPermissionsTileSubtitle;

  /// No description provided for @accountAppVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get accountAppVersionLabel;

  /// No description provided for @accountSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOutButton;

  /// No description provided for @orderSlideToPickup.
  ///
  /// In en, this message translates to:
  /// **'Slide to mark picked up'**
  String get orderSlideToPickup;

  /// No description provided for @orderSlideToDeliver.
  ///
  /// In en, this message translates to:
  /// **'Slide to mark delivered'**
  String get orderSlideToDeliver;

  /// No description provided for @orderCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get orderCopyTooltip;

  /// No description provided for @orderCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get orderCopiedToast;

  /// No description provided for @orderPodViewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Preview photo'**
  String get orderPodViewPhoto;

  /// No description provided for @orderPodRetakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get orderPodRetakePhoto;

  /// No description provided for @orderPodPreviewPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Parcel photo'**
  String get orderPodPreviewPhotoTitle;

  /// No description provided for @orderPodPhotoPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo is archived securely on the server. Preview is unavailable.'**
  String get orderPodPhotoPreviewUnavailable;

  /// No description provided for @orderFieldAssignedAt.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get orderFieldAssignedAt;

  /// No description provided for @orderFieldDeliveredAt.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderFieldDeliveredAt;

  /// No description provided for @orderDeliveredReadOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'Delivery completed. Proof of delivery is archived below.'**
  String get orderDeliveredReadOnlyBanner;

  /// No description provided for @orderSignatureArchivedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Archived recipient signature'**
  String get orderSignatureArchivedSemantics;

  /// No description provided for @accountLanguageEnglishFull.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get accountLanguageEnglishFull;

  /// No description provided for @accountLanguageIndonesianFull.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get accountLanguageIndonesianFull;

  /// No description provided for @presentTorchOnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Turn on flashlight'**
  String get presentTorchOnTooltip;

  /// No description provided for @presentTorchOffTooltip.
  ///
  /// In en, this message translates to:
  /// **'Turn off flashlight'**
  String get presentTorchOffTooltip;

  /// No description provided for @orderJobTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Job #{orderId}'**
  String orderJobTitleFallback(int orderId);

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get orderStatusAssigned;

  /// No description provided for @orderStatusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get orderStatusPickedUp;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @connectionStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectionStatusConnected;

  /// No description provided for @connectionStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connectionStatusConnecting;

  /// No description provided for @connectionStatusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get connectionStatusReconnecting;

  /// No description provided for @connectionStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get connectionStatusDisconnected;

  /// No description provided for @availabilityOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get availabilityOnline;

  /// No description provided for @availabilityBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get availabilityBusy;

  /// No description provided for @availabilityOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get availabilityOffline;

  /// No description provided for @serviceTierInstant.
  ///
  /// In en, this message translates to:
  /// **'Instant'**
  String get serviceTierInstant;

  /// No description provided for @serviceTierSameDay.
  ///
  /// In en, this message translates to:
  /// **'Same Day'**
  String get serviceTierSameDay;

  /// No description provided for @serviceTierRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get serviceTierRegular;

  /// No description provided for @serviceTierCargo.
  ///
  /// In en, this message translates to:
  /// **'Cargo'**
  String get serviceTierCargo;

  /// No description provided for @orderCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelledTitle;

  /// No description provided for @orderUnassignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatch has taken this job off you'**
  String get orderUnassignedTitle;

  /// No description provided for @orderNoLongerActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'This job is no longer active for you'**
  String get orderNoLongerActiveTitle;

  /// No description provided for @orderDetailsHeading.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get orderDetailsHeading;

  /// No description provided for @orderStageDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get orderStageDispatch;

  /// No description provided for @orderStageTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get orderStageTransit;

  /// No description provided for @orderStageComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get orderStageComplete;

  /// No description provided for @orderStageCompletedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{stage}, completed'**
  String orderStageCompletedSemantics(String stage);

  /// No description provided for @orderStageCurrentSemantics.
  ///
  /// In en, this message translates to:
  /// **'{stage}, current step'**
  String orderStageCurrentSemantics(String stage);

  /// No description provided for @orderStageUpcomingSemantics.
  ///
  /// In en, this message translates to:
  /// **'{stage}, upcoming'**
  String orderStageUpcomingSemantics(String stage);

  /// No description provided for @orderPodDoneBadge.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get orderPodDoneBadge;

  /// No description provided for @orderPodRequiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get orderPodRequiredBadge;

  /// No description provided for @orderPodProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total}'**
  String orderPodProgressCount(int completed, int total);

  /// No description provided for @orderPodTapToRetake.
  ///
  /// In en, this message translates to:
  /// **'Tap to retake parcel photo'**
  String get orderPodTapToRetake;

  /// No description provided for @orderPodTapToCapture.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the parcel'**
  String get orderPodTapToCapture;

  /// No description provided for @orderPodTapToResign.
  ///
  /// In en, this message translates to:
  /// **'Tap to update recipient signature'**
  String get orderPodTapToResign;

  /// No description provided for @orderPodTapToSign.
  ///
  /// In en, this message translates to:
  /// **'Collect receiver confirmation'**
  String get orderPodTapToSign;

  /// No description provided for @orderFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get orderFieldStatus;

  /// No description provided for @orderFieldWaybill.
  ///
  /// In en, this message translates to:
  /// **'Waybill'**
  String get orderFieldWaybill;

  /// No description provided for @orderFieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get orderFieldWeight;

  /// No description provided for @orderWeightValue.
  ///
  /// In en, this message translates to:
  /// **'{weightKg} kg'**
  String orderWeightValue(num weightKg);

  /// No description provided for @orderFieldService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get orderFieldService;

  /// No description provided for @orderFieldShippingFee.
  ///
  /// In en, this message translates to:
  /// **'Shipping fee'**
  String get orderFieldShippingFee;

  /// No description provided for @orderPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get orderPickupLabel;

  /// No description provided for @orderPickupStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup · {storeName}'**
  String orderPickupStoreLabel(String storeName);

  /// No description provided for @orderDropoffLabel.
  ///
  /// In en, this message translates to:
  /// **'Dropoff'**
  String get orderDropoffLabel;

  /// No description provided for @orderDropoffRecipientLabel.
  ///
  /// In en, this message translates to:
  /// **'Dropoff · {recipientName}'**
  String orderDropoffRecipientLabel(String recipientName);

  /// No description provided for @orderNavigateToPickupTooltip.
  ///
  /// In en, this message translates to:
  /// **'Navigate to pickup'**
  String get orderNavigateToPickupTooltip;

  /// No description provided for @orderNavigateToDropoffTooltip.
  ///
  /// In en, this message translates to:
  /// **'Navigate to drop-off'**
  String get orderNavigateToDropoffTooltip;

  /// No description provided for @orderPodHeading.
  ///
  /// In en, this message translates to:
  /// **'Proof of Delivery (POD)'**
  String get orderPodHeading;

  /// No description provided for @orderPhotoUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading Photo'**
  String get orderPhotoUploading;

  /// No description provided for @orderPhotoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo Attached'**
  String get orderPhotoAttached;

  /// No description provided for @orderPhotoCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get orderPhotoCapture;

  /// No description provided for @orderSignatureSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get orderSignatureSigned;

  /// No description provided for @orderSignatureAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Signature'**
  String get orderSignatureAdd;

  /// No description provided for @orderPodRequirementHint.
  ///
  /// In en, this message translates to:
  /// **'A photo of the parcel and the receiver\'s signature are both required.'**
  String get orderPodRequirementHint;

  /// No description provided for @orderErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String orderErrorPrefix(String message);

  /// No description provided for @orderMarkingPickedUpSemantics.
  ///
  /// In en, this message translates to:
  /// **'Marking as picked up'**
  String get orderMarkingPickedUpSemantics;

  /// No description provided for @orderMarkPickedUpButton.
  ///
  /// In en, this message translates to:
  /// **'Mark as Picked Up'**
  String get orderMarkPickedUpButton;

  /// No description provided for @orderSubmittingDeliverySemantics.
  ///
  /// In en, this message translates to:
  /// **'Submitting delivery proof'**
  String get orderSubmittingDeliverySemantics;

  /// No description provided for @orderMarkDeliveredButton.
  ///
  /// In en, this message translates to:
  /// **'Mark as Delivered'**
  String get orderMarkDeliveredButton;

  /// No description provided for @signatureDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Signature'**
  String get signatureDialogTitle;

  /// No description provided for @signatureTypedNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient full name'**
  String get signatureTypedNameLabel;

  /// No description provided for @signatureTypedNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Creates a signed receipt image for delivery proof'**
  String get signatureTypedNameHelper;

  /// No description provided for @signatureDrawingSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Recipient signature drawing area'**
  String get signatureDrawingSemanticsLabel;

  /// No description provided for @signatureDrawingSemanticsHint.
  ///
  /// In en, this message translates to:
  /// **'Draw the recipient signature inside the box, or choose Type name above.'**
  String get signatureDrawingSemanticsHint;

  /// No description provided for @signatureSwitchToDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw signature instead'**
  String get signatureSwitchToDraw;

  /// No description provided for @signatureSwitchToTyped.
  ///
  /// In en, this message translates to:
  /// **'Type recipient name instead'**
  String get signatureSwitchToTyped;

  /// No description provided for @signatureValidationTypedMin.
  ///
  /// In en, this message translates to:
  /// **'Enter the recipient name (at least 2 characters).'**
  String get signatureValidationTypedMin;

  /// No description provided for @signatureValidationEmptyPad.
  ///
  /// In en, this message translates to:
  /// **'Draw a signature or switch to typed confirmation.'**
  String get signatureValidationEmptyPad;

  /// No description provided for @signatureValidationCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not capture the signature. Try again.'**
  String get signatureValidationCaptureFailed;

  /// No description provided for @signatureSavingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Saving signature'**
  String get signatureSavingSemantics;

  /// No description provided for @credentialTitle.
  ///
  /// In en, this message translates to:
  /// **'My credential'**
  String get credentialTitle;

  /// No description provided for @credentialLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading courier credential'**
  String get credentialLoadingSemantics;

  /// No description provided for @credentialAbsentIntro.
  ///
  /// In en, this message translates to:
  /// **'A credential lets you show a lender or an employer how much you have delivered and how you are rated, without sharing your account.'**
  String get credentialAbsentIntro;

  /// No description provided for @credentialAskingButton.
  ///
  /// In en, this message translates to:
  /// **'Asking…'**
  String get credentialAskingButton;

  /// No description provided for @credentialGetButton.
  ///
  /// In en, this message translates to:
  /// **'Get my credential'**
  String get credentialGetButton;

  /// No description provided for @credentialFieldDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get credentialFieldDeliveries;

  /// No description provided for @credentialFieldRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get credentialFieldRating;

  /// No description provided for @credentialFieldDaysActive.
  ///
  /// In en, this message translates to:
  /// **'Days active'**
  String get credentialFieldDaysActive;

  /// No description provided for @credentialFieldAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get credentialFieldAsOf;

  /// No description provided for @credentialFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get credentialFieldStatus;

  /// No description provided for @credentialStandingReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get credentialStandingReady;

  /// No description provided for @credentialStandingPending.
  ///
  /// In en, this message translates to:
  /// **'Being issued'**
  String get credentialStandingPending;

  /// No description provided for @credentialStandingSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Replaced by a newer one'**
  String get credentialStandingSuperseded;

  /// No description provided for @credentialShowToVerifierButton.
  ///
  /// In en, this message translates to:
  /// **'Show to a verifier'**
  String get credentialShowToVerifierButton;

  /// No description provided for @credentialUpdateTodayButton.
  ///
  /// In en, this message translates to:
  /// **'Update with today’s numbers'**
  String get credentialUpdateTodayButton;

  /// No description provided for @credentialPrivacyBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified privately with zero-knowledge proof.'**
  String get credentialPrivacyBadge;

  /// No description provided for @presentStepPrivacyBadge.
  ///
  /// In en, this message translates to:
  /// **'Zero-knowledge verification'**
  String get presentStepPrivacyBadge;

  /// No description provided for @presentTitle.
  ///
  /// In en, this message translates to:
  /// **'Show to a verifier'**
  String get presentTitle;

  /// No description provided for @presentProvingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Generating zero-knowledge proof'**
  String get presentProvingSemantics;

  /// No description provided for @presentProvingBody.
  ///
  /// In en, this message translates to:
  /// **'Preparing your answer. This takes about a minute; keep the app open.'**
  String get presentProvingBody;

  /// No description provided for @presentScanPrompt.
  ///
  /// In en, this message translates to:
  /// **'Scan the code the verifier shows you.'**
  String get presentScanPrompt;

  /// No description provided for @presentManualLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Verifier request link'**
  String get presentManualLinkLabel;

  /// No description provided for @presentManualLinkHint.
  ///
  /// In en, this message translates to:
  /// **'kinetix-seal:present?v=1&…'**
  String get presentManualLinkHint;

  /// No description provided for @presentCameraSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code camera scanner'**
  String get presentCameraSemanticsLabel;

  /// No description provided for @presentCameraSemanticsHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the verifier QR code, or enter the request link manually below.'**
  String get presentCameraSemanticsHint;

  /// No description provided for @presentCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable ({errorCode}). Use manual link entry below.'**
  String presentCameraUnavailable(String errorCode);

  /// No description provided for @presentSwitchToScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code instead'**
  String get presentSwitchToScan;

  /// No description provided for @presentSwitchToManual.
  ///
  /// In en, this message translates to:
  /// **'Paste verifier link instead'**
  String get presentSwitchToManual;

  /// No description provided for @presentAskingIntro.
  ///
  /// In en, this message translates to:
  /// **'The verifier will learn only that all of this is true of you:'**
  String get presentAskingIntro;

  /// No description provided for @presentAskingAtLeast.
  ///
  /// In en, this message translates to:
  /// **'at least {value}'**
  String presentAskingAtLeast(String value);

  /// No description provided for @presentAskingNumbersAsOfLabel.
  ///
  /// In en, this message translates to:
  /// **'Numbers as of'**
  String get presentAskingNumbersAsOfLabel;

  /// No description provided for @presentAskingOrLater.
  ///
  /// In en, this message translates to:
  /// **'{date} or later'**
  String presentAskingOrLater(String date);

  /// No description provided for @presentAskingPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'They will not see your name, your exact numbers or your account.'**
  String get presentAskingPrivacyNote;

  /// No description provided for @presentAskingConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get presentAskingConfirmButton;

  /// No description provided for @presentAskingDeclineButton.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get presentAskingDeclineButton;

  /// No description provided for @presentAnsweringIntro.
  ///
  /// In en, this message translates to:
  /// **'Let the verifier scan this, or send them the link. It is valid for an hour.'**
  String get presentAnsweringIntro;

  /// No description provided for @presentAnsweringSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link instead'**
  String get presentAnsweringSendLink;

  /// No description provided for @presentQrSemanticsSingle.
  ///
  /// In en, this message translates to:
  /// **'Verification QR code'**
  String get presentQrSemanticsSingle;

  /// No description provided for @presentQrSemanticsFrame.
  ///
  /// In en, this message translates to:
  /// **'Verification QR code, frame {current} of {total}'**
  String presentQrSemanticsFrame(int current, int total);

  /// No description provided for @presentQrFrameCounter.
  ///
  /// In en, this message translates to:
  /// **'Frame {current} of {total}'**
  String presentQrFrameCounter(int current, int total);

  /// No description provided for @presentQrPreviousFrameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous frame'**
  String get presentQrPreviousFrameTooltip;

  /// No description provided for @presentQrNextFrameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next frame'**
  String get presentQrNextFrameTooltip;

  /// No description provided for @presentQrResumeButton.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get presentQrResumeButton;

  /// No description provided for @presentQrPauseButton.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get presentQrPauseButton;

  /// No description provided for @errorNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Check your connection and try again.'**
  String get errorNetworkUnavailable;

  /// No description provided for @errorRequestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Try again shortly.'**
  String get errorRequestTimedOut;

  /// No description provided for @errorAuthSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again.'**
  String get errorAuthSessionExpired;

  /// No description provided for @errorAuthInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is not correct.'**
  String get errorAuthInvalidCredentials;

  /// No description provided for @errorAuthFleetRefused.
  ///
  /// In en, this message translates to:
  /// **'The fleet refused this session. Sign in again.'**
  String get errorAuthFleetRefused;

  /// No description provided for @errorAuthOtherClient.
  ///
  /// In en, this message translates to:
  /// **'This session was started by another app, so this one cannot renew it. Sign in again.'**
  String get errorAuthOtherClient;

  /// No description provided for @errorAuthRenewalLost.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped while the session was being renewed, so it cannot be renewed safely. Sign in again.'**
  String get errorAuthRenewalLost;

  /// No description provided for @errorUntrustedClient.
  ///
  /// In en, this message translates to:
  /// **'This copy of the app could not prove it is the genuine Kinetix courier app. Install it from Google Play or the App Store.'**
  String get errorUntrustedClient;

  /// No description provided for @errorPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for approval.'**
  String get errorPendingApproval;

  /// No description provided for @errorRegistrationIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Your account has no vehicle yet. Finish registering to continue.'**
  String get errorRegistrationIncomplete;

  /// No description provided for @errorAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'This is an administrator account, and this app is for couriers. Sign in with a courier account.'**
  String get errorAdminAccount;

  /// No description provided for @errorAppUpdateRequiredVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {minimumVersion} or newer is required to continue.'**
  String errorAppUpdateRequiredVersion(String minimumVersion);

  /// No description provided for @errorAppUpdateRequiredGeneric.
  ///
  /// In en, this message translates to:
  /// **'Identity does not accept this version of the app.'**
  String get errorAppUpdateRequiredGeneric;

  /// No description provided for @errorBotChallengeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please complete the security check to continue.'**
  String get errorBotChallengeRequired;

  /// No description provided for @errorBotChallengeFailed.
  ///
  /// In en, this message translates to:
  /// **'Security verification failed. Please try again.'**
  String get errorBotChallengeFailed;

  /// No description provided for @errorBotChallengeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Security verification is unavailable in this build.'**
  String get errorBotChallengeUnavailable;

  /// No description provided for @errorSignInDelayed.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Too many sign-in attempts. Try again in 1 second.} other{Too many sign-in attempts. Try again in {seconds} seconds.}}'**
  String errorSignInDelayed(int seconds);

  /// No description provided for @errorChallengeSpent.
  ///
  /// In en, this message translates to:
  /// **'This sign-in can no longer be completed. Enter your password again.'**
  String get errorChallengeSpent;

  /// No description provided for @errorChallengeExhausted.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes for this sign-in. Enter your password again, then the current code.'**
  String get errorChallengeExhausted;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get errorPermissionDenied;

  /// No description provided for @errorPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied.'**
  String get errorPermissionDeniedForever;

  /// No description provided for @errorPermissionServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services disabled.'**
  String get errorPermissionServiceDisabled;

  /// No description provided for @errorPermissionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location is not available.'**
  String get errorPermissionUnavailable;

  /// No description provided for @errorPodPhotoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be uploaded.'**
  String get errorPodPhotoUploadFailed;

  /// No description provided for @errorPodCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened; check permissions.'**
  String get errorPodCameraUnavailable;

  /// No description provided for @errorPodPhotoNotJpeg.
  ///
  /// In en, this message translates to:
  /// **'The camera did not return a JPEG photo; take it again.'**
  String get errorPodPhotoNotJpeg;

  /// No description provided for @errorPodSignatureInvalid.
  ///
  /// In en, this message translates to:
  /// **'The signature could not be prepared; sign again.'**
  String get errorPodSignatureInvalid;

  /// No description provided for @errorRefusedCheckCredentials.
  ///
  /// In en, this message translates to:
  /// **'Check the email and password.'**
  String get errorRefusedCheckCredentials;

  /// No description provided for @errorRefusedWrongTwoFactorCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid.'**
  String get errorRefusedWrongTwoFactorCode;

  /// No description provided for @errorRefusedInvalidTwoFactorFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code from your authenticator app.'**
  String get errorRefusedInvalidTwoFactorFormat;

  /// No description provided for @errorRefusedCheckRegistration.
  ///
  /// In en, this message translates to:
  /// **'Check the details and submit again.'**
  String get errorRefusedCheckRegistration;

  /// No description provided for @errorRefusedEmailExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errorRefusedEmailExists;

  /// No description provided for @errorRefusedInvalidDispatchFilter.
  ///
  /// In en, this message translates to:
  /// **'The delivery filter was not accepted.'**
  String get errorRefusedInvalidDispatchFilter;

  /// No description provided for @errorRefusedTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute, then try again.'**
  String get errorRefusedTooManyAttempts;

  /// No description provided for @errorRefusedGeneric.
  ///
  /// In en, this message translates to:
  /// **'The request was refused. Check your input and try again.'**
  String get errorRefusedGeneric;

  /// No description provided for @errorServiceUnavailableGeneric.
  ///
  /// In en, this message translates to:
  /// **'Service is temporarily unavailable. Try again shortly.'**
  String get errorServiceUnavailableGeneric;

  /// No description provided for @errorServiceUnavailableFleet.
  ///
  /// In en, this message translates to:
  /// **'The fleet could not be reached. Try again shortly.'**
  String get errorServiceUnavailableFleet;

  /// No description provided for @errorServiceUnavailableSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in is not available right now. Try again shortly.'**
  String get errorServiceUnavailableSignIn;

  /// No description provided for @errorServiceUnavailableSecondFactor.
  ///
  /// In en, this message translates to:
  /// **'The code could not be checked right now. Try again shortly.'**
  String get errorServiceUnavailableSecondFactor;

  /// No description provided for @errorServiceUnavailableRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration did not finish. Submit the same details again; nothing will be duplicated.'**
  String get errorServiceUnavailableRegistration;

  /// No description provided for @errorServiceUnavailableDispatches.
  ///
  /// In en, this message translates to:
  /// **'Recent deliveries could not be loaded right now. Try again shortly.'**
  String get errorServiceUnavailableDispatches;

  /// No description provided for @errorServiceUnavailableWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance could not be reached right now. Try again shortly.'**
  String get errorServiceUnavailableWallet;

  /// No description provided for @errorServiceUnavailableNoProof.
  ///
  /// In en, this message translates to:
  /// **'This phone could not prove the app is genuine just now. Check the connection and try again.'**
  String get errorServiceUnavailableNoProof;

  /// No description provided for @errorServiceUnavailableProofUnverifiable.
  ///
  /// In en, this message translates to:
  /// **'Identity could not check this app just now. Try again shortly.'**
  String get errorServiceUnavailableProofUnverifiable;

  /// No description provided for @errorUnreadableGeneric.
  ///
  /// In en, this message translates to:
  /// **'The server answered in a form this app cannot read. Try again shortly.'**
  String get errorUnreadableGeneric;

  /// No description provided for @errorUnreadableIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity answered in a way this app cannot read. Try again shortly.'**
  String get errorUnreadableIdentity;

  /// No description provided for @errorUnreadableIdentitySession.
  ///
  /// In en, this message translates to:
  /// **'Identity accepted the sign-in, but its answer could not be read. Sign in again.'**
  String get errorUnreadableIdentitySession;

  /// No description provided for @errorUnreadableIdentityRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration finished, but its answer could not be read. Go back and sign in with the same email and password.'**
  String get errorUnreadableIdentityRegistration;

  /// No description provided for @errorUnreadableFleet.
  ///
  /// In en, this message translates to:
  /// **'The fleet answered in a way this app cannot read. Try again shortly.'**
  String get errorUnreadableFleet;

  /// No description provided for @errorUnreadableDispatches.
  ///
  /// In en, this message translates to:
  /// **'The fleet answered with a delivery list this app cannot read.'**
  String get errorUnreadableDispatches;

  /// No description provided for @errorUnreadableWallet.
  ///
  /// In en, this message translates to:
  /// **'Payment answered with a wallet balance this app cannot read.'**
  String get errorUnreadableWallet;

  /// No description provided for @errorUnreadableSeal.
  ///
  /// In en, this message translates to:
  /// **'Seal answered in a form this app cannot read.'**
  String get errorUnreadableSeal;

  /// No description provided for @errorValidationEmailAndPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Email and password are required.'**
  String get errorValidationEmailAndPasswordRequired;

  /// No description provided for @errorValidationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current account password.'**
  String get errorValidationPasswordRequired;

  /// No description provided for @errorRefusedWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Your current password is not correct.'**
  String get errorRefusedWrongPassword;

  /// No description provided for @errorRefusedTwoFactorCodeReused.
  ///
  /// In en, this message translates to:
  /// **'That code has already been used. Wait for the next 6-digit code and try again.'**
  String get errorRefusedTwoFactorCodeReused;

  /// No description provided for @errorRefusedTwoFactorAlreadyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is already enabled on this account.'**
  String get errorRefusedTwoFactorAlreadyEnabled;

  /// No description provided for @errorRefusedTwoFactorNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is not enabled on this account.'**
  String get errorRefusedTwoFactorNotEnabled;

  /// No description provided for @errorRefusedTwoFactorSetupRequired.
  ///
  /// In en, this message translates to:
  /// **'Generate a new authenticator key before activating two-factor authentication.'**
  String get errorRefusedTwoFactorSetupRequired;

  /// No description provided for @walletSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Courier wallet'**
  String get walletSectionLabel;

  /// No description provided for @walletAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get walletAvailableLabel;

  /// No description provided for @walletPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending settlement'**
  String get walletPendingLabel;

  /// No description provided for @walletHiddenMask.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get walletHiddenMask;

  /// No description provided for @walletHideBalanceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide balance'**
  String get walletHideBalanceTooltip;

  /// No description provided for @walletShowBalanceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show balance'**
  String get walletShowBalanceTooltip;

  /// No description provided for @walletBalanceHiddenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance hidden'**
  String get walletBalanceHiddenSemantics;

  /// No description provided for @walletRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get walletRetryAction;

  /// No description provided for @walletLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading wallet balance'**
  String get walletLoadingSemantics;

  /// No description provided for @accountManageTwoFactorButton.
  ///
  /// In en, this message translates to:
  /// **'Manage 2FA'**
  String get accountManageTwoFactorButton;

  /// No description provided for @accountLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading courier account details'**
  String get accountLoadingSemantics;

  /// No description provided for @copyFieldTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy {field}'**
  String copyFieldTooltip(String field);

  /// No description provided for @twoFactorSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor security'**
  String get twoFactorSettingsTitle;

  /// No description provided for @twoFactorStatusHeading.
  ///
  /// In en, this message translates to:
  /// **'Authenticator app'**
  String get twoFactorStatusHeading;

  /// No description provided for @twoFactorStartHeading.
  ///
  /// In en, this message translates to:
  /// **'Verify password to begin'**
  String get twoFactorStartHeading;

  /// No description provided for @twoFactorStartHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your current password to generate a new authenticator setup key.'**
  String get twoFactorStartHint;

  /// No description provided for @twoFactorKeyReadyAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Authenticator key ready. Scan the QR code or copy the manual setup key, then enter the 6-digit code below.'**
  String get twoFactorKeyReadyAnnouncement;

  /// No description provided for @twoFactorEnabledSummary.
  ///
  /// In en, this message translates to:
  /// **'Your courier account requires a 6-digit authenticator code whenever you sign in.'**
  String get twoFactorEnabledSummary;

  /// No description provided for @twoFactorDisabledSummary.
  ///
  /// In en, this message translates to:
  /// **'Protect your account and wallet with a 6-digit code from an authenticator app.'**
  String get twoFactorDisabledSummary;

  /// No description provided for @twoFactorOtherSessionsNotice.
  ///
  /// In en, this message translates to:
  /// **'Changing two-factor authentication signs out all other devices while keeping this phone signed in.'**
  String get twoFactorOtherSessionsNotice;

  /// No description provided for @twoFactorCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get twoFactorCurrentPasswordLabel;

  /// No description provided for @twoFactorCodeInputLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit authenticator code'**
  String get twoFactorCodeInputLabel;

  /// No description provided for @twoFactorGenerateKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Generate authenticator key'**
  String get twoFactorGenerateKeyButton;

  /// No description provided for @twoFactorGeneratingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Generating authenticator key'**
  String get twoFactorGeneratingSemantics;

  /// No description provided for @twoFactorScanHeading.
  ///
  /// In en, this message translates to:
  /// **'1. Scan with authenticator app'**
  String get twoFactorScanHeading;

  /// No description provided for @twoFactorScanInstruction.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code or copy the setup key below into your authenticator app.'**
  String get twoFactorScanInstruction;

  /// No description provided for @twoFactorManualKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual setup key'**
  String get twoFactorManualKeyLabel;

  /// No description provided for @twoFactorQrSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication QR code'**
  String get twoFactorQrSemanticsLabel;

  /// No description provided for @twoFactorVerifyHeading.
  ///
  /// In en, this message translates to:
  /// **'2. Enter code to activate'**
  String get twoFactorVerifyHeading;

  /// No description provided for @twoFactorEnableButton.
  ///
  /// In en, this message translates to:
  /// **'Enable two-factor'**
  String get twoFactorEnableButton;

  /// No description provided for @twoFactorEnablingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Enabling two-factor authentication'**
  String get twoFactorEnablingSemantics;

  /// No description provided for @twoFactorDisableHeading.
  ///
  /// In en, this message translates to:
  /// **'Disable two-factor authentication'**
  String get twoFactorDisableHeading;

  /// No description provided for @twoFactorDisableHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password and a current 6-digit code to turn off two-factor protection.'**
  String get twoFactorDisableHint;

  /// No description provided for @twoFactorDisableButton.
  ///
  /// In en, this message translates to:
  /// **'Disable two-factor'**
  String get twoFactorDisableButton;

  /// No description provided for @twoFactorDisablingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Disabling two-factor authentication'**
  String get twoFactorDisablingSemantics;

  /// No description provided for @twoFactorStartOverButton.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get twoFactorStartOverButton;

  /// No description provided for @twoFactorEnabledFeedback.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is now enabled. Other signed-in devices have been signed out.'**
  String get twoFactorEnabledFeedback;

  /// No description provided for @twoFactorDisabledFeedback.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication has been disabled. Other signed-in devices have been signed out.'**
  String get twoFactorDisabledFeedback;

  /// No description provided for @signatureModeDrawLabel.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get signatureModeDrawLabel;

  /// No description provided for @signatureModeTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type name'**
  String get signatureModeTypeLabel;

  /// No description provided for @signatureDrawPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign above this line'**
  String get signatureDrawPrompt;

  /// No description provided for @signatureRotateHint.
  ///
  /// In en, this message translates to:
  /// **'Rotate phone sideways for more signing space'**
  String get signatureRotateHint;

  /// No description provided for @signatureSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save signature'**
  String get signatureSaveButton;

  /// No description provided for @errorValidationTwoFactorSixDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code from your authenticator app.'**
  String get errorValidationTwoFactorSixDigits;

  /// No description provided for @errorValidationTwoFactorExpired.
  ///
  /// In en, this message translates to:
  /// **'The sign-in request expired. Sign in again.'**
  String get errorValidationTwoFactorExpired;

  /// No description provided for @errorValidationAllFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'All fields are required.'**
  String get errorValidationAllFieldsRequired;

  /// No description provided for @errorValidationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorValidationInvalidEmail;

  /// No description provided for @errorValidationFullNameLength.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name, 2 to 120 characters.'**
  String get errorValidationFullNameLength;

  /// No description provided for @errorValidationInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone number must be 8 to 15 digits, optionally after a +.'**
  String get errorValidationInvalidPhone;

  /// No description provided for @errorValidationVehiclePlateTooLong.
  ///
  /// In en, this message translates to:
  /// **'The vehicle plate can be at most 20 characters.'**
  String get errorValidationVehiclePlateTooLong;

  /// No description provided for @errorValidationCapacityOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Capacity must be a whole number of kilograms from 1 to 5000.'**
  String get errorValidationCapacityOutOfRange;

  /// No description provided for @errorValidationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 12 characters.'**
  String get errorValidationPasswordTooShort;

  /// No description provided for @errorValidationPasswordTooLongBytes.
  ///
  /// In en, this message translates to:
  /// **'Password must be at most 72 bytes; accented letters and emoji take more than one.'**
  String get errorValidationPasswordTooLongBytes;

  /// No description provided for @errorChannelAheadOfServerClock.
  ///
  /// In en, this message translates to:
  /// **'Positions kept while offline were refused because the phone clock is ahead. Set the date and time automatically.'**
  String get errorChannelAheadOfServerClock;

  /// No description provided for @errorChannelForbidden.
  ///
  /// In en, this message translates to:
  /// **'That job belongs to another courier.'**
  String get errorChannelForbidden;

  /// No description provided for @errorChannelInvalidOrderId.
  ///
  /// In en, this message translates to:
  /// **'The job number was not accepted.'**
  String get errorChannelInvalidOrderId;

  /// No description provided for @errorChannelInvalidPhotoHash.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be prepared; take it again.'**
  String get errorChannelInvalidPhotoHash;

  /// No description provided for @errorChannelInvalidProof.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be verified; take it again.'**
  String get errorChannelInvalidProof;

  /// No description provided for @errorChannelInvalidStatus.
  ///
  /// In en, this message translates to:
  /// **'That availability is not accepted.'**
  String get errorChannelInvalidStatus;

  /// No description provided for @errorChannelInvalidTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Your position was refused. Check that the phone\'s date and time are set automatically.'**
  String get errorChannelInvalidTelemetry;

  /// No description provided for @errorChannelInvalidTransition.
  ///
  /// In en, this message translates to:
  /// **'This job cannot move to that step now.'**
  String get errorChannelInvalidTransition;

  /// No description provided for @errorChannelNoActiveJob.
  ///
  /// In en, this message translates to:
  /// **'You can only be busy while carrying a job.'**
  String get errorChannelNoActiveJob;

  /// No description provided for @errorChannelNotFound.
  ///
  /// In en, this message translates to:
  /// **'That job no longer exists.'**
  String get errorChannelNotFound;

  /// No description provided for @errorChannelProofUnverifiable.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be checked just now. Try again in a moment.'**
  String get errorChannelProofUnverifiable;

  /// No description provided for @errorChannelRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many updates were sent; slowing down.'**
  String get errorChannelRateLimited;

  /// No description provided for @errorChannelSignatureRequired.
  ///
  /// In en, this message translates to:
  /// **'The receiver\'s signature is required.'**
  String get errorChannelSignatureRequired;

  /// No description provided for @errorChannelUnlinked.
  ///
  /// In en, this message translates to:
  /// **'This account is not linked to a courier in the fleet.'**
  String get errorChannelUnlinked;

  /// No description provided for @errorChannelUnknown.
  ///
  /// In en, this message translates to:
  /// **'Dispatch could not complete that action ({reason}).'**
  String errorChannelUnknown(String reason);

  /// No description provided for @errorCredentialNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'A credential needs at least one delivered job.'**
  String get errorCredentialNoDeliveries;

  /// No description provided for @errorCredentialIssuedToday.
  ///
  /// In en, this message translates to:
  /// **'A credential was already issued today on another phone. Try again tomorrow.'**
  String get errorCredentialIssuedToday;

  /// No description provided for @errorCredentialFactsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your deliveries and ratings are being updated. Try again in a minute.'**
  String get errorCredentialFactsUnavailable;

  /// No description provided for @errorCredentialCourierRequired.
  ///
  /// In en, this message translates to:
  /// **'Only a courier account holds a courier credential.'**
  String get errorCredentialCourierRequired;

  /// No description provided for @errorCredentialRegistryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Credentials cannot be checked now. Try again later.'**
  String get errorCredentialRegistryUnavailable;

  /// No description provided for @errorCredentialNotIssuedYet.
  ///
  /// In en, this message translates to:
  /// **'Your credential is still being issued. It is usually ready within a minute.'**
  String get errorCredentialNotIssuedYet;

  /// No description provided for @errorCredentialNoCredential.
  ///
  /// In en, this message translates to:
  /// **'Ask for your credential first.'**
  String get errorCredentialNoCredential;

  /// No description provided for @errorCredentialNotARequest.
  ///
  /// In en, this message translates to:
  /// **'That code is not a request to show a credential.'**
  String get errorCredentialNotARequest;

  /// No description provided for @errorCredentialOtherRegistry.
  ///
  /// In en, this message translates to:
  /// **'That request is for credentials this app does not hold. Ask the verifier for a new code.'**
  String get errorCredentialOtherRegistry;

  /// No description provided for @errorCredentialUnknownPredicate.
  ///
  /// In en, this message translates to:
  /// **'That request asks for something this phone does not know yet. Open the credential screen to update it, then scan again.'**
  String get errorCredentialUnknownPredicate;

  /// No description provided for @errorCredentialInsecureAnswer.
  ///
  /// In en, this message translates to:
  /// **'That request does not say where to send the answer safely.'**
  String get errorCredentialInsecureAnswer;

  /// No description provided for @errorCredentialHolderFailed.
  ///
  /// In en, this message translates to:
  /// **'The credential could not be shown. Try again.'**
  String get errorCredentialHolderFailed;

  /// No description provided for @errorCredentialStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone could not keep what seal sent. Open the credential screen again.'**
  String get errorCredentialStorageFailed;

  /// No description provided for @errorCredentialUnknown.
  ///
  /// In en, this message translates to:
  /// **'Credential error ({reason}).'**
  String errorCredentialUnknown(String reason);

  /// No description provided for @errorRefusedNotificationDeviceRejected.
  ///
  /// In en, this message translates to:
  /// **'This device could not be linked for push alerts. Try syncing again later.'**
  String get errorRefusedNotificationDeviceRejected;

  /// No description provided for @errorRefusedNotificationVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Device ownership verification did not match. Sync again to request a new check.'**
  String get errorRefusedNotificationVerificationFailed;

  /// No description provided for @errorRefusedNotificationRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Push verification was requested recently. Wait a moment before syncing again.'**
  String get errorRefusedNotificationRateLimited;

  /// No description provided for @errorServiceUnavailableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notification service is temporarily unreachable. Try again shortly.'**
  String get errorServiceUnavailableNotifications;

  /// No description provided for @errorUnreadableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from notification service. Try again.'**
  String get errorUnreadableNotifications;

  /// No description provided for @accountNotificationsTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get accountNotificationsTileTitle;

  /// No description provided for @accountNotificationsTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatch alerts, call wake-ups, and device status'**
  String get accountNotificationsTileSubtitle;

  /// No description provided for @accountNotificationsBadgeOn.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get accountNotificationsBadgeOn;

  /// No description provided for @accountNotificationsBadgeVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get accountNotificationsBadgeVerifying;

  /// No description provided for @accountNotificationsBadgeNeedsSync.
  ///
  /// In en, this message translates to:
  /// **'Needs sync'**
  String get accountNotificationsBadgeNeedsSync;

  /// No description provided for @accountNotificationsBadgeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get accountNotificationsBadgeOff;

  /// No description provided for @notificationPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable dispatch & call alerts'**
  String get notificationPromptTitle;

  /// No description provided for @notificationPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so new delivery jobs and voice calls wake this phone while the app is in the background.'**
  String get notificationPromptBody;

  /// No description provided for @notificationPromptEnableAction.
  ///
  /// In en, this message translates to:
  /// **'Enable alerts'**
  String get notificationPromptEnableAction;

  /// No description provided for @notificationPromptSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notificationPromptSettingsAction;

  /// No description provided for @notificationPromptDismissTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss notification reminder'**
  String get notificationPromptDismissTooltip;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationPermissionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert permission'**
  String get notificationPermissionCardTitle;

  /// No description provided for @notificationPermissionBadgeOn.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get notificationPermissionBadgeOn;

  /// No description provided for @notificationPermissionBadgeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationPermissionBadgeOff;

  /// No description provided for @notificationPermissionBadgeBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get notificationPermissionBadgeBlocked;

  /// No description provided for @notificationPermissionGrantedBody.
  ///
  /// In en, this message translates to:
  /// **'This phone can deliver dispatch assignments and incoming voice calls while Kinetix Courier runs in the background.'**
  String get notificationPermissionGrantedBody;

  /// No description provided for @notificationPermissionPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications to receive urgent delivery assignments and incoming buyer or merchant calls.'**
  String get notificationPermissionPromptBody;

  /// No description provided for @notificationPermissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are currently disabled. Enable them so you do not miss assigned deliveries.'**
  String get notificationPermissionDeniedBody;

  /// No description provided for @notificationPermissionBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is blocked in system settings. Open system settings to allow Kinetix Courier alerts.'**
  String get notificationPermissionBlockedBody;

  /// No description provided for @notificationAllowAction.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationAllowAction;

  /// No description provided for @notificationRequestingPermissionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Requesting notification permission'**
  String get notificationRequestingPermissionSemantics;

  /// No description provided for @notificationOpenSystemSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open system settings'**
  String get notificationOpenSystemSettingsAction;

  /// No description provided for @notificationDeviceCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Device registration'**
  String get notificationDeviceCardTitle;

  /// No description provided for @notificationDeviceBadgeRegistered.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get notificationDeviceBadgeRegistered;

  /// No description provided for @notificationDeviceBadgeVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get notificationDeviceBadgeVerifying;

  /// No description provided for @notificationDeviceBadgeRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Cooling down'**
  String get notificationDeviceBadgeRateLimited;

  /// No description provided for @notificationDeviceBadgeRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get notificationDeviceBadgeRejected;

  /// No description provided for @notificationDeviceBadgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get notificationDeviceBadgeUnavailable;

  /// No description provided for @notificationDeviceBadgeUnregistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get notificationDeviceBadgeUnregistered;

  /// No description provided for @notificationMetaPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get notificationMetaPlatform;

  /// No description provided for @notificationMetaToken.
  ///
  /// In en, this message translates to:
  /// **'Device token'**
  String get notificationMetaToken;

  /// No description provided for @notificationMetaOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get notificationMetaOwnership;

  /// No description provided for @notificationTokenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not issued yet'**
  String get notificationTokenUnavailable;

  /// No description provided for @notificationOwnershipVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified for this courier'**
  String get notificationOwnershipVerified;

  /// No description provided for @notificationOwnershipPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for silent check'**
  String get notificationOwnershipPending;

  /// No description provided for @notificationOwnershipRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Waiting for retry window'**
  String get notificationOwnershipRateLimited;

  /// No description provided for @notificationOwnershipRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected by push service'**
  String get notificationOwnershipRejected;

  /// No description provided for @notificationOwnershipUnregistered.
  ///
  /// In en, this message translates to:
  /// **'Not linked yet'**
  String get notificationOwnershipUnregistered;

  /// No description provided for @notificationSyncDeviceAction.
  ///
  /// In en, this message translates to:
  /// **'Sync push device'**
  String get notificationSyncDeviceAction;

  /// No description provided for @notificationSyncingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Syncing push device registration'**
  String get notificationSyncingSemantics;

  /// No description provided for @notificationSyncSucceededNotice.
  ///
  /// In en, this message translates to:
  /// **'Push device registration synced.'**
  String get notificationSyncSucceededNotice;

  /// No description provided for @notificationChannelsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert channels'**
  String get notificationChannelsCardTitle;

  /// No description provided for @notificationChannelDispatchName.
  ///
  /// In en, this message translates to:
  /// **'Dispatch & order alerts'**
  String get notificationChannelDispatchName;

  /// No description provided for @notificationChannelDispatchDesc.
  ///
  /// In en, this message translates to:
  /// **'High-priority alerts for new delivery assignments and route updates.'**
  String get notificationChannelDispatchDesc;

  /// No description provided for @notificationChannelCallsName.
  ///
  /// In en, this message translates to:
  /// **'Incoming voice calls'**
  String get notificationChannelCallsName;

  /// No description provided for @notificationChannelCallsDesc.
  ///
  /// In en, this message translates to:
  /// **'Urgent wake-up alerts when a buyer or merchant calls on an active order.'**
  String get notificationChannelCallsDesc;

  /// No description provided for @notificationChannelGeneralName.
  ///
  /// In en, this message translates to:
  /// **'General updates'**
  String get notificationChannelGeneralName;

  /// No description provided for @notificationChannelGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'Account, verification, and operational status notices.'**
  String get notificationChannelGeneralDesc;

  /// No description provided for @notificationSignOutFooter.
  ///
  /// In en, this message translates to:
  /// **'Signing out automatically unlinks this handset so another courier will not receive your alerts.'**
  String get notificationSignOutFooter;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @chatInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get chatInboxTitle;

  /// No description provided for @chatInboxConversationsHeading.
  ///
  /// In en, this message translates to:
  /// **'Active conversations'**
  String get chatInboxConversationsHeading;

  /// No description provided for @chatInboxRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh conversations'**
  String get chatInboxRefreshTooltip;

  /// No description provided for @chatInboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatInboxEmptyTitle;

  /// No description provided for @chatInboxEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a chat with a merchant or buyer from an active delivery to coordinate pickup and dropoff.'**
  String get chatInboxEmptyBody;

  /// No description provided for @chatInboxRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get chatInboxRetryAction;

  /// No description provided for @chatInboxLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading conversations'**
  String get chatInboxLoadingSemantics;

  /// No description provided for @chatInboxConversationSemantics.
  ///
  /// In en, this message translates to:
  /// **'{counterpart}, {status}, {unreadSummary}, {preview}'**
  String chatInboxConversationSemantics(
    String counterpart,
    String status,
    String unreadSummary,
    String preview,
  );

  /// No description provided for @chatConnectionStatusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Chat connection: {status}'**
  String chatConnectionStatusSemantics(String status);

  /// No description provided for @chatSenderYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatSenderYou;

  /// No description provided for @chatMessageRetryTapHint.
  ///
  /// In en, this message translates to:
  /// **'retry sending message'**
  String get chatMessageRetryTapHint;

  /// No description provided for @chatNewMessageAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New message from {sender}: {body}'**
  String chatNewMessageAnnouncement(String sender, String body);

  /// No description provided for @chatUnreadCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unread messages} =1{1 unread message} other{{count} unread messages}}'**
  String chatUnreadCountLabel(int count);

  /// No description provided for @chatNoMessagesYetPreview.
  ///
  /// In en, this message translates to:
  /// **'Open thread to start chatting'**
  String get chatNoMessagesYetPreview;

  /// No description provided for @chatOrderTag.
  ///
  /// In en, this message translates to:
  /// **'Order {orderNumber}'**
  String chatOrderTag(String orderNumber);

  /// No description provided for @chatCounterpartDefaultMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get chatCounterpartDefaultMerchant;

  /// No description provided for @chatCounterpartDefaultBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get chatCounterpartDefaultBuyer;

  /// No description provided for @chatCounterpartFallback.
  ///
  /// In en, this message translates to:
  /// **'Participant {shortId}'**
  String chatCounterpartFallback(String shortId);

  /// No description provided for @chatStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get chatStatusLive;

  /// No description provided for @chatStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get chatStatusConnecting;

  /// No description provided for @chatStatusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting'**
  String get chatStatusReconnecting;

  /// No description provided for @chatStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get chatStatusOffline;

  /// No description provided for @chatPresenceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chatPresenceOnline;

  /// No description provided for @chatPresenceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get chatPresenceOffline;

  /// No description provided for @chatThreadEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages in this thread'**
  String get chatThreadEmptyTitle;

  /// No description provided for @chatThreadEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Send a quick note about arrival time, gate access, or dropoff instructions.'**
  String get chatThreadEmptyBody;

  /// No description provided for @chatThreadLoadingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading messages'**
  String get chatThreadLoadingSemantics;

  /// No description provided for @chatLoadEarlierAction.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get chatLoadEarlierAction;

  /// No description provided for @chatLoadingEarlierSemantics.
  ///
  /// In en, this message translates to:
  /// **'Loading earlier messages'**
  String get chatLoadingEarlierSemantics;

  /// No description provided for @chatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get chatComposerHint;

  /// No description provided for @chatComposerSemantics.
  ///
  /// In en, this message translates to:
  /// **'Message input'**
  String get chatComposerSemantics;

  /// No description provided for @chatSendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSendTooltip;

  /// No description provided for @chatMessageStatusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get chatMessageStatusSending;

  /// No description provided for @chatMessageStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatMessageStatusSent;

  /// No description provided for @chatMessageStatusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get chatMessageStatusRead;

  /// No description provided for @chatMessageStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent · Tap to retry'**
  String get chatMessageStatusFailed;

  /// No description provided for @chatMessageRetrySemantics.
  ///
  /// In en, this message translates to:
  /// **'Message failed to send. Tap to retry.'**
  String get chatMessageRetrySemantics;

  /// No description provided for @chatConnectionNoticeReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to chat server. Messages will resume automatically.'**
  String get chatConnectionNoticeReconnecting;

  /// No description provided for @chatConnectionNoticeOffline.
  ///
  /// In en, this message translates to:
  /// **'Chat connection is offline. Messages cannot be sent right now.'**
  String get chatConnectionNoticeOffline;

  /// No description provided for @orderContactHeading.
  ///
  /// In en, this message translates to:
  /// **'Order messaging'**
  String get orderContactHeading;

  /// No description provided for @orderChatMerchantButton.
  ///
  /// In en, this message translates to:
  /// **'Chat merchant'**
  String get orderChatMerchantButton;

  /// No description provided for @orderChatBuyerButton.
  ///
  /// In en, this message translates to:
  /// **'Chat buyer'**
  String get orderChatBuyerButton;

  /// No description provided for @orderOpeningChatSemantics.
  ///
  /// In en, this message translates to:
  /// **'Opening conversation'**
  String get orderOpeningChatSemantics;

  /// No description provided for @errorRefusedChatConversationNotFound.
  ///
  /// In en, this message translates to:
  /// **'That conversation could not be found or is no longer accessible.'**
  String get errorRefusedChatConversationNotFound;

  /// No description provided for @errorRefusedChatUnknownPrincipal.
  ///
  /// In en, this message translates to:
  /// **'The recipient account could not be found.'**
  String get errorRefusedChatUnknownPrincipal;

  /// No description provided for @errorRefusedChatConversationWithSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot start a conversation with your own account.'**
  String get errorRefusedChatConversationWithSelf;

  /// No description provided for @errorRefusedChatRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You are sending chat messages too fast. Please wait a moment and try again.'**
  String get errorRefusedChatRateLimited;

  /// No description provided for @errorRefusedChatCommandRefused.
  ///
  /// In en, this message translates to:
  /// **'The chat server could not process that action. Please try again.'**
  String get errorRefusedChatCommandRefused;

  /// No description provided for @errorServiceUnavailableChat.
  ///
  /// In en, this message translates to:
  /// **'Chat service is temporarily unavailable. Please try again shortly.'**
  String get errorServiceUnavailableChat;

  /// No description provided for @errorUnreadableChat.
  ///
  /// In en, this message translates to:
  /// **'Received an unexpected response from the chat service.'**
  String get errorUnreadableChat;

  /// No description provided for @errorValidationChatMessageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a message before sending.'**
  String get errorValidationChatMessageEmpty;

  /// No description provided for @errorValidationChatMessageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message exceeds the 4,000-byte limit.'**
  String get errorValidationChatMessageTooLong;

  /// No description provided for @errorValidationChatMessageInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Message contains unsupported control characters.'**
  String get errorValidationChatMessageInvalidChars;

  /// No description provided for @errorValidationChatConversationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Conversation details are invalid. Refresh and try again.'**
  String get errorValidationChatConversationInvalid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
