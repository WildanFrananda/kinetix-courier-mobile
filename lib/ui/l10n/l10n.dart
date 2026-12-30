import 'package:flutter/widgets.dart';
import 'package:kinetix_courier/generated/l10n/app_localizations.dart';

export 'package:kinetix_courier/generated/l10n/app_localizations.dart';
export 'package:kinetix_courier/ui/l10n/failure_message_mapper.dart';
export 'package:kinetix_courier/ui/l10n/localized_display_extensions.dart';

extension KinetixL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
