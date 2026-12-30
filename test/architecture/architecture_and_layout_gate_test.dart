import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/config/app_config.dart';

final RegExp _packageImportPattern = new RegExp(
  r'''^import\s+['"]package:kinetix_courier/([^/]+)/''',
);
final RegExp _stringLiteralPattern = new RegExp(r'''(['"])([^'"\n]*)\1''');

const Map<String, Set<String>> _allowedLayerImports = <String, Set<String>>{
  'core': <String>{'core'},
  'models': <String>{'models', 'core'},
  'dto': <String>{'dto', 'models', 'core'},
  'mixins': <String>{'mixins', 'core'},
  'extensions': <String>{'extensions', 'models', 'core'},
  'services': <String>{'services', 'dto', 'models', 'core', 'mixins'},
  'repositories': <String>{
    'repositories',
    'services',
    'dto',
    'models',
    'state',
    'core',
    'mixins',
  },
  'state': <String>{'state', 'models', 'core'},
  'routes': <String>{'routes', 'models', 'ui', 'viewmodels', 'di', 'core'},
  'viewmodels': <String>{
    'viewmodels',
    'repositories',
    'services',
    'state',
    'routes',
    'models',
    'core',
    'mixins',
  },
  'ui': <String>{
    'ui',
    'viewmodels',
    'state',
    'routes',
    'models',
    'core',
    'extensions',
    'generated',
  },
};

const Set<String> _featureGroupedLayers = <String>{
  'dto',
  'models',
  'repositories',
  'state',
  'viewmodels',
};

const Set<String> _allowedRootBarrels = <String>{
  'dto/dto.dart',
  'models/models.dart',
  'state/state.dart',
};

List<String> findImportDirectionViolations({
  required String relPath,
  required List<String> lines,
}) {
  final List<String> segments = relPath.split('/');
  if (segments.length < 2) {
    return const <String>[];
  }

  final String layer = segments.first;
  final Set<String>? allowed = _allowedLayerImports[layer];
  if (allowed == null) {
    return const <String>[];
  }

  final List<String> violations = <String>[];
  for (int i = 0; i < lines.length; i++) {
    final RegExpMatch? match = _packageImportPattern.firstMatch(
      lines[i].trim(),
    );
    if (match == null) {
      continue;
    }

    final String targetLayer = match.group(1)!;
    if (relPath == 'ui/app.dart' && targetLayer == 'di') {
      continue;
    }

    if (!allowed.contains(targetLayer)) {
      violations.add(
        '$relPath:${i + 1} imports disallowed layer "$targetLayer"',
      );
    }
  }

  return violations;
}

List<String> findFailureProseViolations({
  required String relPath,
  required String source,
}) {
  final List<String> violations = <String>[];
  if (source.contains('String get message')) {
    violations.add('$relPath defines a display-text message getter');
  }

  for (final RegExpMatch match in _stringLiteralPattern.allMatches(source)) {
    final String value = match.group(2) ?? '';
    if (value.contains(' ') && value.length > 8) {
      violations.add('$relPath contains prose literal "$value"');
    }
  }

  return violations;
}

List<File> _dartFiles(Directory root) {
  return root
      .listSync(recursive: true)
      .whereType<File>()
      .where((File f) => f.path.endsWith('.dart'))
      .toList(growable: false);
}

String _relativeToLib(Directory libDir, File file) {
  final String normalizedRoot = libDir.path.replaceAll('\\', '/');
  final String normalizedFile = file.path.replaceAll('\\', '/');
  return normalizedFile.substring(normalizedRoot.length + 1);
}

void main() {
  final Directory libDir = new Directory('lib');

  test('gate scanners catch violating synthetic snippets', () {
    expect(
      findImportDirectionViolations(
        relPath: 'services/auth/bad.dart',
        lines: const <String>[
          "import 'package:kinetix_courier/repositories/auth/session_repository.dart';",
        ],
      ),
      isNotEmpty,
    );
    expect(
      findImportDirectionViolations(
        relPath: 'ui/screens/auth/bad_screen.dart',
        lines: const <String>[
          "import 'package:kinetix_courier/repositories/auth/session_repository.dart';",
          "import 'package:kinetix_courier/services/auth/driver_api.dart';",
          "import 'package:kinetix_courier/dto/auth/login_request.dart';",
        ],
      ),
      hasLength(3),
    );
    expect(
      findImportDirectionViolations(
        relPath: 'core/config/bad.dart',
        lines: const <String>[
          "import 'package:kinetix_courier/models/order/order.dart';",
        ],
      ),
      isNotEmpty,
    );
    expect(
      findFailureProseViolations(
        relPath: 'core/failure/bad_failure.dart',
        source: "class BadFailure { String get message => 'Something broke'; }",
      ),
      hasLength(2),
    );
  });

  test('enforces strict layer import direction across lib/', () {
    final List<String> violations = <String>[];

    for (final File file in _dartFiles(libDir)) {
      final String rel = _relativeToLib(libDir, file);
      if (rel.startsWith('generated/') || rel.startsWith('di/')) {
        continue;
      }

      violations.addAll(
        findImportDirectionViolations(
          relPath: rel,
          lines: file.readAsLinesSync(),
        ),
      );
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('enforces feature subfolder grouping across layers', () {
    final List<String> violations = <String>[];

    for (final File file in _dartFiles(libDir)) {
      final String rel = _relativeToLib(libDir, file);
      if (rel.startsWith('generated/')) {
        continue;
      }

      final List<String> segments = rel.split('/');
      if (_featureGroupedLayers.contains(segments.first) &&
          segments.length < 3 &&
          !_allowedRootBarrels.contains(rel)) {
        violations.add('$rel must live in a feature subfolder');
      }

      if (rel.startsWith('ui/screens/') && segments.length < 4) {
        violations.add(
          '$rel must live in a feature subfolder under ui/screens/',
        );
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test(
    'isolates all freezed and json/retrofit generated files in lib/generated/',
    () {
      final List<String> violations = <String>[];

      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        final bool isGeneratedPart =
            rel.endsWith('.g.dart') || rel.endsWith('.freezed.dart');
        if (isGeneratedPart && !rel.startsWith('generated/')) {
          violations.add('$rel must be generated under lib/generated/');
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test('forbids display prose inside lib/core/failure/', () {
    final Directory failureDir = new Directory('lib/core/failure');
    final List<String> violations = <String>[];

    for (final File file in _dartFiles(failureDir)) {
      final String rel = _relativeToLib(libDir, file);
      violations.addAll(
        findFailureProseViolations(
          relPath: rel,
          source: file.readAsStringSync(),
        ),
      );
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('forbids imperative Navigator routing in lib/ui/screens/', () {
    final Directory screensDir = new Directory('lib/ui/screens');
    final List<String> violations = <String>[];

    for (final File file in _dartFiles(screensDir)) {
      final String rel = _relativeToLib(libDir, file);
      final String source = file.readAsStringSync();
      if (source.contains('Navigator.of(') || source.contains('pushNamed(')) {
        violations.add('$rel uses imperative Navigator API directly');
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('forbids UI imports in ViewModels and raw print calls in lib/', () {
    final List<String> violations = <String>[];
    final RegExp rawPrintPattern = new RegExp(r'\b(print|debugPrint)\s*\(');

    for (final File file in _dartFiles(libDir)) {
      final String rel = _relativeToLib(libDir, file);
      if (rel.startsWith('generated/')) {
        continue;
      }

      final String source = file.readAsStringSync();
      if (rel.startsWith('viewmodels/')) {
        if (source.contains('package:flutter/material.dart') ||
            source.contains('package:flutter/widgets.dart') ||
            source.contains('package:kinetix_courier/ui/')) {
          violations.add('$rel imports Flutter UI widgets or lib/ui/');
        }
      }

      if (rel != 'core/logging/app_logger.dart' &&
          rawPrintPattern.hasMatch(source)) {
        violations.add('$rel calls print/debugPrint instead of AppLogger');
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test(
    'forbids fromEnvironment in lib/ and keeps appVersion synced with pubspec.yaml',
    () {
      final List<String> violations = <String>[];
      final RegExp fromEnvPattern = new RegExp(
        r'\b(String|bool|int)\.fromEnvironment\s*\(',
      );

      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        if (rel.startsWith('generated/')) {
          continue;
        }

        if (fromEnvPattern.hasMatch(file.readAsStringSync())) {
          violations.add('$rel uses fromEnvironment instead of Envied');
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));

      final String pubspec = new File('pubspec.yaml').readAsStringSync();
      final RegExpMatch? match = new RegExp(
        r'^version:\s*([^\s+]+)',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull);
      expect(AppConfig.appVersion, match!.group(1));
    },
  );
}
