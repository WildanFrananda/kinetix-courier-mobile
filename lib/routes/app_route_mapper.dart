import 'package:flutter/material.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/models/auth/current_user.dart';
import 'package:kinetix_courier/models/order/order.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/ui/screens/auth/login_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/pending_approval_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/register_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/two_factor_settings_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_inbox_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_thread_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/credential_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/present_screen.dart';
import 'package:kinetix_courier/ui/screens/notification/notification_settings_screen.dart';
import 'package:kinetix_courier/ui/screens/order/order_screen.dart';
import 'package:kinetix_courier/ui/screens/root/splash_screen.dart';
import 'package:kinetix_courier/ui/screens/root/update_required_screen.dart';
import 'package:kinetix_courier/ui/screens/tracking/tracking_screen.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/pending_approval_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/two_factor_settings_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:kinetix_courier/viewmodels/credential/credential_view_model.dart';
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart';
import 'package:kinetix_courier/viewmodels/notification/notification_settings_view_model.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/splash_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:provider/provider.dart';

class AppRouteMapper {
  const AppRouteMapper();

  Page<dynamic> toPage(AppRoute route) {
    return switch (route) {
      SplashRoute() => MaterialPage<void>(
        key: const ValueKey<String>('splash'),
        child: _inject<SplashViewModel>(const SplashScreen()),
      ),
      LoginRoute() => MaterialPage<void>(
        key: const ValueKey<String>('login'),
        child: _inject<LoginViewModel>(const LoginScreen()),
      ),
      RegisterRoute() => MaterialPage<void>(
        key: const ValueKey<String>('register'),
        child: _inject<RegisterViewModel>(const RegisterScreen()),
      ),
      PendingApprovalRoute() => MaterialPage<void>(
        key: const ValueKey<String>('pending-approval'),
        child: _inject<PendingApprovalViewModel>(const PendingApprovalScreen()),
      ),
      UpdateRequiredRoute(
        :final String? minimumVersion,
        :final String? storeUrl,
      ) =>
        MaterialPage<void>(
          key: const ValueKey<String>('update-required'),
          child: ChangeNotifierProvider<UpdateRequiredViewModel>(
            create: (_) =>
                AppInjection.getIt<UpdateRequiredViewModel>()
                  ..bind(minimumVersion: minimumVersion, storeUrl: storeUrl),
            child: const UpdateRequiredScreen(),
          ),
        ),
      TrackingRoute() => MaterialPage<void>(
        key: const ValueKey<String>('tracking'),
        child: MultiProvider(
          providers: <ChangeNotifierProvider<ChangeNotifier>>[
            ChangeNotifierProvider<TrackingViewModel>(
              create: (_) => AppInjection.getIt<TrackingViewModel>(),
            ),
            ChangeNotifierProvider<ChatInboxViewModel>(
              create: (_) => AppInjection.getIt<ChatInboxViewModel>(),
            ),
          ],
          child: const TrackingScreen(),
        ),
      ),
      CredentialRoute() => MaterialPage<void>(
        key: const ValueKey<String>('credential'),
        child: _inject<CredentialViewModel>(const CredentialScreen()),
      ),
      PresentRoute() => MaterialPage<void>(
        key: const ValueKey<String>('present'),
        child: _inject<PresentViewModel>(const PresentScreen()),
      ),
      OrderRoute(:final Order order) => MaterialPage<void>(
        key: ValueKey<String>('order-${order.id}'),
        child: _inject<OrderViewModel>(OrderScreen(order: order)),
      ),
      TwoFactorSettingsRoute(:final CurrentUser user) => MaterialPage<void>(
        key: ValueKey<String>('two-factor-settings-${user.userId}'),
        child: ChangeNotifierProvider<TwoFactorSettingsViewModel>(
          create: (_) =>
              AppInjection.getIt<TwoFactorSettingsViewModel>()
                ..bind(user: user),
          child: const TwoFactorSettingsScreen(),
        ),
      ),
      NotificationSettingsRoute() => MaterialPage<void>(
        key: const ValueKey<String>('notification-settings'),
        child: _inject<NotificationSettingsViewModel>(
          const NotificationSettingsScreen(),
        ),
      ),
      ChatInboxRoute() => MaterialPage<void>(
        key: const ValueKey<String>('chat-inbox'),
        child: _inject<ChatInboxViewModel>(const ChatInboxScreen()),
      ),
      ChatThreadRoute(
        :final String conversationId,
        :final String counterpartPrincipalId,
        :final String counterpartLabel,
        :final String? orderNumber,
        :final bool counterpartOnline,
      ) =>
        MaterialPage<void>(
          key: ValueKey<String>('chat-thread-$conversationId'),
          child: ChangeNotifierProvider<ChatThreadViewModel>(
            create: (_) => AppInjection.getIt<ChatThreadViewModel>()
              ..bind(
                conversationId: conversationId,
                counterpartPrincipalId: counterpartPrincipalId,
                counterpartLabel: counterpartLabel,
                orderNumber: orderNumber,
                counterpartOnline: counterpartOnline,
              ),
            child: const ChatThreadScreen(),
          ),
        ),
    };
  }

  Widget _inject<T extends ChangeNotifier>(Widget child) {
    return ChangeNotifierProvider<T>(
      create: (_) => AppInjection.getIt<T>(),
      child: child,
    );
  }
}
