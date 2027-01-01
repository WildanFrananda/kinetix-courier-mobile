// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:kinetix_courier/core/config/turnstile_config.dart' as _i806;
import 'package:kinetix_courier/di/register_module.dart' as _i365;
import 'package:kinetix_courier/repositories/auth/session_repository.dart'
    as _i822;
import 'package:kinetix_courier/repositories/auth/session_repository_impl.dart'
    as _i563;
import 'package:kinetix_courier/repositories/chat/chat_repository.dart'
    as _i778;
import 'package:kinetix_courier/repositories/chat/chat_repository_impl.dart'
    as _i382;
import 'package:kinetix_courier/repositories/credential/credential_repository.dart'
    as _i431;
import 'package:kinetix_courier/repositories/credential/credential_repository_impl.dart'
    as _i220;
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart'
    as _i212;
import 'package:kinetix_courier/repositories/notification/push_notification_repository_impl.dart'
    as _i872;
import 'package:kinetix_courier/repositories/order/order_repository.dart'
    as _i70;
import 'package:kinetix_courier/repositories/order/order_repository_impl.dart'
    as _i181;
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart'
    as _i199;
import 'package:kinetix_courier/repositories/tracking/connection_repository_impl.dart'
    as _i442;
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart'
    as _i567;
import 'package:kinetix_courier/repositories/tracking/duty_repository_impl.dart'
    as _i808;
import 'package:kinetix_courier/repositories/wallet/wallet_repository.dart'
    as _i765;
import 'package:kinetix_courier/repositories/wallet/wallet_repository_impl.dart'
    as _i110;
import 'package:kinetix_courier/routes/app_router_state.dart' as _i662;
import 'package:kinetix_courier/services/attestation/client_proof.dart'
    as _i654;
import 'package:kinetix_courier/services/attestation/client_proof_source.dart'
    as _i327;
import 'package:kinetix_courier/services/attestation/firebase_client_proof_source.dart'
    as _i151;
import 'package:kinetix_courier/services/auth/driver_api.dart' as _i840;
import 'package:kinetix_courier/services/auth/fleet_standing.dart' as _i857;
import 'package:kinetix_courier/services/auth/session_renewer.dart' as _i309;
import 'package:kinetix_courier/services/auth/token_store.dart' as _i1042;
import 'package:kinetix_courier/services/channel/channel_client.dart' as _i224;
import 'package:kinetix_courier/services/chat/chat_input_validator.dart'
    as _i451;
import 'package:kinetix_courier/services/chat/chat_mqtt_client.dart' as _i794;
import 'package:kinetix_courier/services/chat/communication_api.dart' as _i374;
import 'package:kinetix_courier/services/chat/communication_error_classifier.dart'
    as _i360;
import 'package:kinetix_courier/services/chat/communication_proto_codec.dart'
    as _i698;
import 'package:kinetix_courier/services/chat/default_chat_mqtt_client.dart'
    as _i862;
import 'package:kinetix_courier/services/chat/jwt_expiry_extractor.dart'
    as _i757;
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart' as _i917;
import 'package:kinetix_courier/services/chat/mqtt5_transport.dart' as _i867;
import 'package:kinetix_courier/services/chat/tls_socket_mqtt5_transport.dart'
    as _i713;
import 'package:kinetix_courier/services/device/maps_launcher.dart' as _i854;
import 'package:kinetix_courier/services/device/screen_wake.dart' as _i61;
import 'package:kinetix_courier/services/device/share_sheet.dart' as _i59;
import 'package:kinetix_courier/services/device/store_launcher.dart' as _i33;
import 'package:kinetix_courier/services/location/location_service.dart'
    as _i1004;
import 'package:kinetix_courier/services/notification/device_notification_permission_service.dart'
    as _i779;
import 'package:kinetix_courier/services/notification/fcm_client.dart' as _i62;
import 'package:kinetix_courier/services/notification/firebase_fcm_client.dart'
    as _i976;
import 'package:kinetix_courier/services/notification/flutter_local_notification_service.dart'
    as _i746;
import 'package:kinetix_courier/services/notification/local_notification_service.dart'
    as _i331;
import 'package:kinetix_courier/services/notification/notification_api.dart'
    as _i586;
import 'package:kinetix_courier/services/notification/notification_permission_service.dart'
    as _i611;
import 'package:kinetix_courier/services/notification/push_token_store.dart'
    as _i615;
import 'package:kinetix_courier/services/offline/offline_position_store.dart'
    as _i157;
import 'package:kinetix_courier/services/seal/holder_runtime.dart' as _i485;
import 'package:kinetix_courier/services/seal/holder_vault.dart' as _i841;
import 'package:kinetix_courier/services/seal/seal_api.dart' as _i559;
import 'package:kinetix_courier/services/storage/app_preferences_store.dart'
    as _i676;
import 'package:kinetix_courier/services/storage/pod_photo_picker.dart'
    as _i160;
import 'package:kinetix_courier/services/storage/pod_photo_uploader.dart'
    as _i557;
import 'package:kinetix_courier/services/storage/proof_draft_store.dart'
    as _i199;
import 'package:kinetix_courier/services/wallet/wallet_api.dart' as _i377;
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart' as _i138;
import 'package:kinetix_courier/viewmodels/auth/pending_approval_view_model.dart'
    as _i294;
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart'
    as _i490;
import 'package:kinetix_courier/viewmodels/auth/two_factor_settings_view_model.dart'
    as _i543;
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart'
    as _i301;
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart'
    as _i84;
import 'package:kinetix_courier/viewmodels/credential/credential_view_model.dart'
    as _i944;
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart'
    as _i90;
import 'package:kinetix_courier/viewmodels/notification/notification_settings_view_model.dart'
    as _i774;
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart'
    as _i148;
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart'
    as _i1034;
import 'package:kinetix_courier/viewmodels/root/app_root_view_model.dart'
    as _i754;
import 'package:kinetix_courier/viewmodels/root/splash_view_model.dart' as _i47;
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart'
    as _i634;
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart'
    as _i971;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.singleton<_i662.AppRouterState>(() => _i662.AppRouterState());
    gh.lazySingleton<_i806.TurnstileConfig>(
      () => registerModule.turnstileConfig,
    );
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i224.ChannelClient>(
      () => _i224.ChannelClient(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i451.ChatInputValidator>(
      () => const _i451.ChatInputValidator(),
    );
    gh.lazySingleton<_i360.CommunicationErrorClassifier>(
      () => const _i360.CommunicationErrorClassifier(),
    );
    gh.lazySingleton<_i698.CommunicationProtoCodec>(
      () => const _i698.CommunicationProtoCodec(),
    );
    gh.lazySingleton<_i757.JwtExpiryExtractor>(
      () => const _i757.JwtExpiryExtractor(),
    );
    gh.lazySingleton<_i917.Mqtt5PacketCodec>(
      () => const _i917.Mqtt5PacketCodec(),
    );
    gh.lazySingleton<_i854.MapsLauncher>(() => _i854.MapsLauncher());
    gh.lazySingleton<_i61.ScreenWake>(() => _i61.ScreenWake());
    gh.lazySingleton<_i59.ShareSheet>(() => _i59.ShareSheet());
    gh.lazySingleton<_i33.StoreLauncher>(() => _i33.StoreLauncher());
    gh.lazySingleton<_i1004.LocationService>(() => _i1004.LocationService());
    gh.lazySingleton<_i615.PushTokenStore>(
      () => _i615.PushTokenStore(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i157.OfflinePositionStore>(
      () => _i157.OfflinePositionStore(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i485.HolderRuntime>(
      () => _i485.HolderRuntime(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i676.AppPreferencesStore>(
      () => _i676.AppPreferencesStore(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i160.PodPhotoPicker>(() => _i160.PodPhotoPicker());
    gh.lazySingleton<_i199.ProofDraftStore>(
      () => _i199.ProofDraftStore(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i327.ClientProofSource>(
      () => _i151.FirebaseClientProofSource(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.storageDio,
      instanceName: 'storage',
    );
    gh.lazySingleton<_i567.DutyRepository>(
      () => _i808.DutyRepositoryImpl(
        gh<_i1004.LocationService>(),
        gh<_i224.ChannelClient>(),
        gh<_i157.OfflinePositionStore>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i62.FcmClient>(() => _i976.FirebaseFcmClient());
    gh.factory<_i634.UpdateRequiredViewModel>(
      () => _i634.UpdateRequiredViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i33.StoreLauncher>(),
      ),
    );
    gh.lazySingleton<_i1042.TokenStore>(
      () => _i1042.TokenStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i841.HolderVault>(
      () => _i841.HolderVault(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i557.PodPhotoUploader>(
      () => _i557.PodPhotoUploader(gh<_i361.Dio>(instanceName: 'storage')),
    );
    gh.lazySingleton<_i611.NotificationPermissionService>(
      () => _i779.DeviceNotificationPermissionService(),
    );
    gh.lazySingleton<_i840.DriverApi>(
      () => registerModule.driverApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i559.SealApi>(
      () => registerModule.sealApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i377.WalletApi>(
      () => registerModule.walletApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i586.NotificationApi>(
      () => registerModule.notificationApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i374.CommunicationApi>(
      () => registerModule.communicationApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i331.LocalNotificationService>(
      () => _i746.FlutterLocalNotificationService(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i867.Mqtt5Transport>(
      () => _i713.TlsSocketMqtt5Transport(gh<_i917.Mqtt5PacketCodec>()),
    );
    gh.lazySingleton<_i654.ClientProof>(
      () => _i654.ClientProof(gh<_i327.ClientProofSource>()),
    );
    gh.lazySingleton<_i309.SessionRenewer>(
      () => _i309.SessionRenewer(
        gh<_i840.DriverApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i654.ClientProof>(),
      ),
    );
    gh.lazySingleton<_i1034.AppPreferencesViewModel>(
      () => _i1034.AppPreferencesViewModel(gh<_i676.AppPreferencesStore>()),
    );
    gh.lazySingleton<_i765.WalletRepository>(
      () => _i110.WalletRepositoryImpl(
        gh<_i377.WalletApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
      ),
    );
    gh.lazySingleton<_i431.CredentialRepository>(
      () => _i220.CredentialRepositoryImpl(
        gh<_i559.SealApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
        gh<_i841.HolderVault>(),
        gh<_i485.HolderRuntime>(),
      ),
    );
    gh.lazySingleton<_i794.ChatMqttClient>(
      () => _i862.DefaultChatMqttClient(
        gh<_i867.Mqtt5Transport>(),
        gh<_i917.Mqtt5PacketCodec>(),
        gh<_i698.CommunicationProtoCodec>(),
        gh<_i451.ChatInputValidator>(),
        gh<_i360.CommunicationErrorClassifier>(),
        gh<_i757.JwtExpiryExtractor>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i857.FleetStanding>(
      () => _i857.FleetStanding(gh<_i840.DriverApi>()),
    );
    gh.lazySingleton<_i212.PushNotificationRepository>(
      () => _i872.PushNotificationRepositoryImpl(
        gh<_i586.NotificationApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
        gh<_i615.PushTokenStore>(),
        gh<_i62.FcmClient>(),
        gh<_i331.LocalNotificationService>(),
        gh<_i611.NotificationPermissionService>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i944.CredentialViewModel>(
      () => _i944.CredentialViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i431.CredentialRepository>(),
      ),
    );
    gh.factory<_i90.PresentViewModel>(
      () => _i90.PresentViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i431.CredentialRepository>(),
        gh<_i61.ScreenWake>(),
        gh<_i59.ShareSheet>(),
      ),
    );
    gh.lazySingleton<_i778.ChatRepository>(
      () => _i382.ChatRepositoryImpl(
        gh<_i374.CommunicationApi>(),
        gh<_i794.ChatMqttClient>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
        gh<_i360.CommunicationErrorClassifier>(),
      ),
    );
    gh.lazySingleton<_i70.OrderRepository>(
      () => _i181.OrderRepositoryImpl(
        gh<_i224.ChannelClient>(),
        gh<_i557.PodPhotoUploader>(),
        gh<_i199.ProofDraftStore>(),
        gh<_i160.PodPhotoPicker>(),
        gh<_i840.DriverApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
      ),
    );
    gh.lazySingleton<_i199.ConnectionRepository>(
      () => _i442.ConnectionRepositoryImpl(
        gh<_i224.ChannelClient>(),
        gh<_i309.SessionRenewer>(),
        gh<_i857.FleetStanding>(),
        gh<_i1042.TokenStore>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i774.NotificationSettingsViewModel>(
      () => _i774.NotificationSettingsViewModel(
        gh<_i212.PushNotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i754.AppRootViewModel>(
      () => _i754.AppRootViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i199.ConnectionRepository>(),
        gh<_i485.HolderRuntime>(),
        gh<_i212.PushNotificationRepository>(),
      ),
    );
    gh.factory<_i84.ChatThreadViewModel>(
      () => _i84.ChatThreadViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i778.ChatRepository>(),
        gh<_i451.ChatInputValidator>(),
      ),
    );
    gh.factory<_i301.ChatInboxViewModel>(
      () => _i301.ChatInboxViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i778.ChatRepository>(),
      ),
    );
    gh.factory<_i148.OrderViewModel>(
      () => _i148.OrderViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i70.OrderRepository>(),
        gh<_i854.MapsLauncher>(),
        gh<_i778.ChatRepository>(),
      ),
    );
    gh.lazySingleton<_i822.SessionRepository>(
      () => _i563.SessionRepositoryImpl(
        gh<_i840.DriverApi>(),
        gh<_i1042.TokenStore>(),
        gh<_i309.SessionRenewer>(),
        gh<_i857.FleetStanding>(),
        gh<_i654.ClientProof>(),
        gh<_i841.HolderVault>(),
        gh<_i212.PushNotificationRepository>(),
        gh<_i778.ChatRepository>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i294.PendingApprovalViewModel>(
      () => _i294.PendingApprovalViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i822.SessionRepository>(),
      ),
    );
    gh.factory<_i47.SplashViewModel>(
      () => _i47.SplashViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i822.SessionRepository>(),
      ),
    );
    gh.factory<_i543.TwoFactorSettingsViewModel>(
      () => _i543.TwoFactorSettingsViewModel(
        gh<_i822.SessionRepository>(),
        gh<_i662.AppRouterState>(),
      ),
    );
    gh.factory<_i971.TrackingViewModel>(
      () => _i971.TrackingViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i199.ConnectionRepository>(),
        gh<_i70.OrderRepository>(),
        gh<_i567.DutyRepository>(),
        gh<_i822.SessionRepository>(),
        gh<_i765.WalletRepository>(),
        gh<_i212.PushNotificationRepository>(),
      ),
    );
    gh.factory<_i138.LoginViewModel>(
      () => _i138.LoginViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i822.SessionRepository>(),
        gh<_i806.TurnstileConfig>(),
      ),
    );
    gh.factory<_i490.RegisterViewModel>(
      () => _i490.RegisterViewModel(
        gh<_i662.AppRouterState>(),
        gh<_i822.SessionRepository>(),
        gh<_i806.TurnstileConfig>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i365.RegisterModule {}
