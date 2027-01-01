import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.problems, super.key});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) => context.l10n.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.light(),
      darkTheme: KinetixTheme.dark(),
      highContrastTheme: KinetixTheme.highContrastLight(),
      highContrastDarkTheme: KinetixTheme.highContrastDark(),
      home: Builder(
        builder: (BuildContext context) {
          final AppLocalizations l10n = context.l10n;

          return Scaffold(
            appBar: AppBar(title: Text(l10n.configErrorTitle)),
            body: AdaptivePageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: KinetixMark(size: 40),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.configErrorBody,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final String problem in problems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: StatusBanner(message: problem, liveRegion: false),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
