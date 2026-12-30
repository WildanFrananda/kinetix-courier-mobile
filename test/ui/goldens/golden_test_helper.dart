import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

bool _fontsLoaded = false;

Future<void> loadGoldenFonts() async {
  if (_fontsLoaded) {
    return;
  }

  final FontLoader jakartaLoader = new FontLoader(KinetixTypography.fontFamily);
  const List<String> jakartaFiles = <String>[
    'assets/fonts/plus_jakarta_sans_regular.ttf',
    'assets/fonts/plus_jakarta_sans_medium.ttf',
    'assets/fonts/plus_jakarta_sans_semibold.ttf',
    'assets/fonts/plus_jakarta_sans_bold.ttf',
  ];

  for (final String path in jakartaFiles) {
    final File file = new File(path);
    if (file.existsSync()) {
      final Uint8List bytes = file.readAsBytesSync();
      jakartaLoader.addFont(
        new Future<ByteData>.value(new ByteData.sublistView(bytes)),
      );
    }
  }
  await jakartaLoader.load();

  final File? materialIconsFile = _findMaterialIconsFont();
  if (materialIconsFile != null) {
    final Uint8List bytes = materialIconsFile.readAsBytesSync();
    final FontLoader iconsLoader = new FontLoader('MaterialIcons')
      ..addFont(new Future<ByteData>.value(new ByteData.sublistView(bytes)));
    await iconsLoader.load();
  }

  _fontsLoaded = true;
}

File? _findMaterialIconsFont() {
  const String relFontPath =
      'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final List<String> candidates = <String>[
    if (Platform.environment['FLUTTER_ROOT'] != null)
      '${Platform.environment['FLUTTER_ROOT']}/$relFontPath',
    '.fvm/flutter_sdk/$relFontPath',
  ];

  for (final String candidate in candidates) {
    final File file = new File(candidate);
    if (file.existsSync()) {
      return file;
    }
  }

  Directory current = new File(Platform.resolvedExecutable).parent;
  for (int i = 0; i < 8; i++) {
    final File candidate = new File('${current.path}/$relFontPath');
    if (candidate.existsSync()) {
      return candidate;
    }

    final Directory parent = current.parent;
    if (parent.path == current.path) {
      break;
    }

    current = parent;
  }

  return null;
}

class KinetixGoldenFileComparator extends LocalFileComparator {
  KinetixGoldenFileComparator(super.testFile, {required this.threshold});

  final double threshold;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final ComparisonResult result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );

    if (!result.passed && result.diffPercent <= threshold) {
      return true;
    }

    if (!result.passed) {
      final String error = await generateFailureOutput(result, golden, basedir);
      throw new FlutterError(error);
    }

    return result.passed;
  }
}

void configureGoldenComparator(String testFilePath) {
  final GoldenFileComparator previous = goldenFileComparator;
  final double threshold = Platform.isMacOS ? 0.002 : 0.06;

  setUpAll(() {
    goldenFileComparator = new KinetixGoldenFileComparator(
      Uri.file(testFilePath),
      threshold: threshold,
    );
  });

  tearDownAll(() {
    goldenFileComparator = previous;
  });
}

Future<void> pumpGoldenScreen(
  WidgetTester tester, {
  required Widget screen,
  required ThemeData theme,
  Locale locale = const Locale('en'),
  Size logicalSize = const Size(412, 892),
  double devicePixelRatio = 2.0,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = logicalSize * devicePixelRatio;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme.copyWith(splashFactory: InkRipple.splashFactory),
      home: MediaQuery(
        data: MediaQueryData(
          size: logicalSize,
          devicePixelRatio: devicePixelRatio,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
