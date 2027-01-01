import 'package:kinetix_courier/models/auth/current_user.dart';
import 'package:kinetix_courier/models/order/order.dart';

sealed class AppRoute {
  const AppRoute();
}

class SplashRoute extends AppRoute {
  const SplashRoute();
}

class LoginRoute extends AppRoute {
  const LoginRoute();
}

class RegisterRoute extends AppRoute {
  const RegisterRoute();
}

class PendingApprovalRoute extends AppRoute {
  const PendingApprovalRoute();
}

class UpdateRequiredRoute extends AppRoute {
  const UpdateRequiredRoute({this.minimumVersion, this.storeUrl});

  final String? minimumVersion;
  final String? storeUrl;
}

class TrackingRoute extends AppRoute {
  const TrackingRoute();
}

class OrderRoute extends AppRoute {
  const OrderRoute({required this.order});

  final Order order;
}

class CredentialRoute extends AppRoute {
  const CredentialRoute();
}

class PresentRoute extends AppRoute {
  const PresentRoute();
}

class TwoFactorSettingsRoute extends AppRoute {
  const TwoFactorSettingsRoute({required this.user});

  final CurrentUser user;
}

class NotificationSettingsRoute extends AppRoute {
  const NotificationSettingsRoute();
}

class ChatInboxRoute extends AppRoute {
  const ChatInboxRoute();
}

class ChatThreadRoute extends AppRoute {
  const ChatThreadRoute({
    required this.conversationId,
    required this.counterpartPrincipalId,
    required this.counterpartLabel,
    this.orderNumber,
    this.counterpartOnline = false,
  });

  final String conversationId;
  final String counterpartPrincipalId;
  final String counterpartLabel;
  final String? orderNumber;
  final bool counterpartOnline;
}
