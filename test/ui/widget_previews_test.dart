import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/previews/kinetix_component_previews.dart';
import 'package:kinetix_courier/ui/previews/kinetix_preview_annotations.dart';

Future<void> _pumpPreview(
  WidgetTester tester, {
  required Preview config,
  required Widget child,
}) async {
  final Brightness brightness = config.brightness ?? Brightness.dark;
  final PreviewThemeData themeData =
      config.theme?.call() ?? KinetixComponentPreview.themeData();
  final (ThemeData? materialTheme, _) = themeData.themeForBrightness(
    brightness,
  );
  final PreviewLocalizationsData loc =
      config.localizations?.call() ?? KinetixComponentPreview.localizationsEn();
  final Size size = config.size ?? const Size(412, 600);
  final Widget wrapped = config.wrapper != null
      ? config.wrapper!(child)
      : child;

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    MaterialApp(
      locale: loc.locale,
      supportedLocales: loc.supportedLocales,
      localizationsDelegates: loc.localizationsDelegates,
      theme: materialTheme?.copyWith(splashFactory: InkRipple.splashFactory),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(config.textScaleFactor ?? 1.0),
        ),
        child: wrapped,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test(
    'KinetixComponentPreview builds Light, Dark, ID, and High Contrast configs',
    () {
      const KinetixComponentPreview annotation = KinetixComponentPreview(
        name: 'Route Card',
        group: 'Courier Operations',
        size: Size(412, 260),
        includeIndonesian: true,
        includeHighContrast: true,
      );

      final List<Preview> expanded = annotation.transform();
      expect(expanded, hasLength(4));
      expect(expanded.map((Preview p) => p.name).toList(), <String>[
        'Route Card · Dark',
        'Route Card · Light',
        'Route Card · Dark (ID)',
        'Route Card · High Contrast Dark',
      ]);
      expect(expanded[0].theme!().materialDark?.brightness, Brightness.dark);
      expect(expanded[1].theme!().materialLight?.brightness, Brightness.light);
      expect(expanded[2].localizations!().locale, const Locale('id'));
      expect(
        expanded[3].theme!().materialDark?.scaffoldBackgroundColor,
        const Color(0xFF000000),
      );
    },
  );

  testWidgets('all Kinetix widget previews render cleanly without overflow', (
    WidgetTester tester,
  ) async {
    final List<(KinetixComponentPreview, Widget Function())> catalog =
        <(KinetixComponentPreview, Widget Function())>[
          (
            const KinetixComponentPreview(
              name: 'Brand Marks',
              group: 'Brand & Status',
              size: Size(360, 140),
            ),
            KinetixComponentPreviews.kinetixMarkPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Status Pills',
              group: 'Brand & Status',
              size: Size(390, 220),
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixStatusPillsPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Icon Badges',
              group: 'Brand & Status',
              size: Size(390, 140),
            ),
            KinetixComponentPreviews.kinetixIconBadgesPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Status Banners',
              group: 'Brand & Status',
              size: Size(412, 340),
              includeIndonesian: true,
            ),
            KinetixComponentPreviews.kinetixStatusBannersPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Section Header',
              group: 'Brand & Status',
              size: Size(412, 120),
            ),
            KinetixComponentPreviews.kinetixSectionHeaderPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Delivery Stage Stepper',
              group: 'Courier Operations',
              size: Size(412, 120),
              edgeToEdge: true,
              includeIndonesian: true,
            ),
            KinetixComponentPreviews.kinetixStageStepperPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Route Stops Card',
              group: 'Courier Operations',
              size: Size(412, 260),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixRouteStopsCardPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Mini Route Preview',
              group: 'Courier Operations',
              size: Size(412, 180),
            ),
            KinetixComponentPreviews.kinetixMiniRoutePreviewCard,
          ),
          (
            const KinetixComponentPreview(
              name: 'Slide To Confirm',
              group: 'Courier Operations',
              size: Size(412, 190),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixSlideToConfirmPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Signature Thumbnail',
              group: 'Courier Operations',
              size: Size(412, 140),
            ),
            KinetixComponentPreviews.kinetixSignatureThumbnailPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Sticky Bottom Action Bar',
              group: 'Courier Operations',
              size: Size(412, 110),
              edgeToEdge: true,
              includeIndonesian: true,
            ),
            KinetixComponentPreviews.kinetixBottomActionBarPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Copyable Long Details',
              group: 'Data & Loading',
              size: Size(412, 220),
            ),
            KinetixComponentPreviews.kinetixCopyableDetailRowsPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Delivery Details Card',
              group: 'Data & Loading',
              size: Size(412, 260),
            ),
            KinetixComponentPreviews.kinetixKeyValueRowsPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Delivery Details (200% Scale)',
              group: 'Accessibility',
              size: Size(412, 380),
              textScaleFactor: 2.0,
            ),
            KinetixComponentPreviews.kinetixKeyValueRowsLargeScalePreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Card Skeletons',
              group: 'Data & Loading',
              size: Size(412, 240),
            ),
            KinetixComponentPreviews.kinetixSkeletonsPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Architectural Loaders',
              group: 'Data & Loading',
              size: Size(412, 160),
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixLoadersPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Courier Wallet Balance Card',
              group: 'Courier Operations',
              size: Size(412, 340),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixWalletBalanceCardPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Notification Permission Banner',
              group: 'Courier Operations',
              size: Size(412, 220),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixNotificationBannerPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Chat Bubbles',
              group: 'Messaging',
              size: Size(412, 320),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixChatBubblesPreview,
          ),
          (
            const KinetixComponentPreview(
              name: 'Conversation Tiles',
              group: 'Messaging',
              size: Size(412, 260),
              includeIndonesian: true,
              includeHighContrast: true,
            ),
            KinetixComponentPreviews.kinetixConversationTilesPreview,
          ),
        ];

    for (final (KinetixComponentPreview meta, Widget Function() builder)
        in catalog) {
      for (final Preview config in meta.transform()) {
        await _pumpPreview(tester, config: config, child: builder());
        expect(
          tester.takeException(),
          isNull,
          reason: 'Preview "${config.name}" threw an exception',
        );
      }
    }
  });
}
