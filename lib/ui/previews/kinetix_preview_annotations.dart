import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

PreviewThemeData kinetixPreviewTheme() => PreviewThemeData(
  materialLight: KinetixTheme.light(),
  materialDark: KinetixTheme.dark(),
);

PreviewThemeData kinetixHighContrastPreviewTheme() => PreviewThemeData(
  materialLight: KinetixTheme.highContrastLight(),
  materialDark: KinetixTheme.highContrastDark(),
);

PreviewLocalizationsData kinetixPreviewLocalizationsEn() =>
    const PreviewLocalizationsData(
      locale: Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );

PreviewLocalizationsData kinetixPreviewLocalizationsId() =>
    const PreviewLocalizationsData(
      locale: Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );

Widget kinetixPreviewSurface(Widget child) => Builder(
  builder: (BuildContext context) => Material(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: child,
    ),
  ),
);

Widget kinetixPreviewEdgeToEdgeSurface(Widget child) => Builder(
  builder: (BuildContext context) =>
      Material(color: Theme.of(context).scaffoldBackgroundColor, child: child),
);

final class KinetixComponentPreview extends MultiPreview {
  const KinetixComponentPreview({
    required this.name,
    required this.group,
    this.size,
    this.textScaleFactor,
    this.edgeToEdge = false,
    this.includeIndonesian = false,
    this.includeHighContrast = false,
  });

  final String name;
  final String group;
  final Size? size;
  final double? textScaleFactor;
  final bool edgeToEdge;
  final bool includeIndonesian;
  final bool includeHighContrast;

  @override
  List<Preview> get previews => const <Preview>[
    Preview(brightness: Brightness.dark),
    Preview(brightness: Brightness.light),
  ];

  @override
  List<Preview> transform() {
    final WidgetWrapper surfaceWrapper = edgeToEdge
        ? kinetixPreviewEdgeToEdgeSurface
        : kinetixPreviewSurface;
    final List<Preview> base = super.transform();
    final List<Preview> built = <Preview>[
      for (final Preview preview in base)
        (preview.toBuilder()
              ..group = group
              ..name =
                  '$name · ${preview.brightness == Brightness.dark ? 'Dark' : 'Light'}'
              ..theme = kinetixPreviewTheme
              ..localizations = kinetixPreviewLocalizationsEn
              ..size = size
              ..textScaleFactor = textScaleFactor
              ..wrapper = surfaceWrapper)
            .build(),
    ];

    if (includeIndonesian) {
      built.add(
        (PreviewBuilder()
              ..group = group
              ..name = '$name · Dark (ID)'
              ..brightness = Brightness.dark
              ..theme = kinetixPreviewTheme
              ..localizations = kinetixPreviewLocalizationsId
              ..size = size
              ..textScaleFactor = textScaleFactor
              ..wrapper = surfaceWrapper)
            .build(),
      );
    }

    if (includeHighContrast) {
      built.add(
        (PreviewBuilder()
              ..group = group
              ..name = '$name · High Contrast Dark'
              ..brightness = Brightness.dark
              ..theme = kinetixHighContrastPreviewTheme
              ..localizations = kinetixPreviewLocalizationsEn
              ..size = size
              ..textScaleFactor = textScaleFactor
              ..wrapper = surfaceWrapper)
            .build(),
      );
    }

    return built;
  }
}
