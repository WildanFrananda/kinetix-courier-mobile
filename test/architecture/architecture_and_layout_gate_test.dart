import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/config/app_config.dart';

final RegExp _packageImportPattern = new RegExp(
  r'''^import\s+['"]package:kinetix_courier/([^/]+)/''',
);
final RegExp _stringLiteralPattern = new RegExp(r'''(['"])([^'"\n]*)\1''');
final RegExp _classDeclPattern = new RegExp(
  r'^(?:abstract\s+|sealed\s+|final\s+|base\s+|interface\s+|mixin\s+)?class\s+(_?\w+)\b([^{]*)',
  multiLine: true,
);
final RegExp _disallowedFilenameTokenPattern = new RegExp(
  r'(^|_)(fase\d*|tahap\d*|phase\d*|sprint\d*|milestone\d*|wip|temp|tmp|misc|fixes)(_|\.)',
  caseSensitive: false,
);
final RegExp _topLevelClassHeaderPattern = new RegExp(
  r'^((?:(?:abstract|sealed|final|base|interface|mixin)\s+)*)class\s+(_?\w+)\b([^{;]*)',
);
final RegExp _allowedTopLevelDeclarationPattern = new RegExp(
  r'^(?:(?:import|export|part|library|enum|extension|typedef)\b|(?:base\s+)?mixin\b|(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*class\b)',
);
final RegExp _mainEntrypointPattern = new RegExp(
  r'^(?:Future<\s*void\s*>|void)\s+main\s*\(',
);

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

List<String> findUiPrivateClassViolations({
  required String relPath,
  required String source,
}) {
  if (!relPath.startsWith('ui/')) {
    return const <String>[];
  }

  final List<String> publicClasses = <String>[];
  final List<String> privateNonStateClasses = <String>[];
  final RegExp stateExtendsPattern = new RegExp(r'\bextends\s+State<');

  for (final RegExpMatch match in _classDeclPattern.allMatches(source)) {
    final String name = match.group(1)!;
    final String header = match.group(2) ?? '';
    if (!name.startsWith('_')) {
      publicClasses.add(name);
      continue;
    }

    final bool isWidgetState =
        name.endsWith('State') && stateExtendsPattern.hasMatch(header);
    if (!isWidgetState) {
      privateNonStateClasses.add(name);
    }
  }

  if (privateNonStateClasses.isEmpty) {
    return const <String>[];
  }

  final List<String> violations = <String>[];
  if (relPath == 'ui/app.dart' || relPath.startsWith('ui/screens/')) {
    violations.add(
      '$relPath defines private UI class(es) ${privateNonStateClasses.join(', ')}; '
      'extract each to its own part-of file under lib/ui/widgets/',
    );

    return violations;
  }

  if (publicClasses.isNotEmpty) {
    violations.add(
      '$relPath mixes public class(es) (${publicClasses.join(', ')}) with '
      'private class(es) (${privateNonStateClasses.join(', ')}); '
      'extract each private class to its own part-of file',
    );
  }

  if (privateNonStateClasses.length > 1) {
    violations.add(
      '$relPath bundles multiple private UI classes '
      '(${privateNonStateClasses.join(', ')}); keep strictly one private class per file',
    );
  }

  return violations;
}

List<String> findDisallowedFilenameViolations({required String relPath}) {
  final String fileName = relPath.split('/').last;
  final RegExpMatch? match = _disallowedFilenameTokenPattern.firstMatch(
    fileName,
  );
  if (match == null) {
    return const <String>[];
  }

  final String message =
      '$relPath uses milestone/catch-all filename token "${match.group(2)}"; '
      'name files in English after the domain, screen, ViewModel, or widget they own';

  return <String>[message];
}

List<({int line, String text})> _extractTopLevelDeclarations(String source) {
  final List<({int line, String text})> declarations =
      <({int line, String text})>[];
  final StringBuffer current = new StringBuffer();
  int currentStartLine = 0;
  int line = 1;
  int braceDepth = 0;
  int parenDepth = 0;
  int blockCommentDepth = 0;
  bool inLineComment = false;
  String? activeQuote;
  bool rawString = false;

  void flushCurrent() {
    final String text = current.toString().trim();
    current.clear();
    if (text.isNotEmpty) {
      declarations.add((line: currentStartLine, text: text));
    }
    currentStartLine = 0;
  }

  void appendTopChar(String char) {
    if (current.isEmpty && char.trim().isEmpty) {
      return;
    }
    if (current.isEmpty) {
      currentStartLine = line;
    }
    current.write(char);
  }

  int i = 0;
  final int n = source.length;
  while (i < n) {
    final String ch = source[i];
    final String next = i + 1 < n ? source[i + 1] : '';
    final String triple = i + 3 <= n ? source.substring(i, i + 3) : '';

    if (inLineComment) {
      if (ch == '\n') {
        inLineComment = false;
        line += 1;
        if (braceDepth == 0) {
          appendTopChar(' ');
        }
      }
      i += 1;
      continue;
    }

    if (blockCommentDepth > 0) {
      if (ch == '/' && next == '*') {
        blockCommentDepth += 1;
        i += 2;
      } else if (ch == '*' && next == '/') {
        blockCommentDepth -= 1;
        i += 2;
      } else {
        if (ch == '\n') {
          line += 1;
        }
        i += 1;
      }
      continue;
    }

    if (activeQuote != null) {
      if (!rawString && ch == r'\' && i + 1 < n) {
        if (next == '\n') {
          line += 1;
        }
        i += 2;
        continue;
      }
      if (activeQuote.length == 3 && triple == activeQuote) {
        activeQuote = null;
        rawString = false;
        i += 3;
        continue;
      }
      if (activeQuote.length == 1 && ch == activeQuote) {
        activeQuote = null;
        rawString = false;
        i += 1;
        continue;
      }
      if (ch == '\n') {
        line += 1;
      }
      i += 1;
      continue;
    }

    if (ch == '/' && next == '/') {
      inLineComment = true;
      i += 2;
      continue;
    }

    if (ch == '/' && next == '*') {
      blockCommentDepth = 1;
      i += 2;
      continue;
    }

    if (ch == 'r' && (next == "'" || next == '"')) {
      final String afterRawTriple = i + 4 <= n
          ? source.substring(i + 1, i + 4)
          : '';
      if (afterRawTriple == "'''" || afterRawTriple == '"""') {
        activeQuote = afterRawTriple;
        rawString = true;
        if (braceDepth == 0) {
          appendTopChar('""');
        }
        i += 4;
        continue;
      }
      activeQuote = next;
      rawString = true;
      if (braceDepth == 0) {
        appendTopChar('""');
      }
      i += 2;
      continue;
    }

    if (triple == "'''" || triple == '"""') {
      activeQuote = triple;
      rawString = false;
      if (braceDepth == 0) {
        appendTopChar('""');
      }
      i += 3;
      continue;
    }

    if (ch == "'" || ch == '"') {
      activeQuote = ch;
      rawString = false;
      if (braceDepth == 0) {
        appendTopChar('""');
      }
      i += 1;
      continue;
    }

    if (ch == '(') {
      parenDepth += 1;
      if (braceDepth == 0) {
        appendTopChar(ch);
      }
      i += 1;
      continue;
    }

    if (ch == ')') {
      if (parenDepth > 0) {
        parenDepth -= 1;
      }
      if (braceDepth == 0) {
        appendTopChar(ch);
      }
      i += 1;
      continue;
    }

    if (ch == '{') {
      if (braceDepth == 0) {
        appendTopChar('{');
      }
      braceDepth += 1;
      i += 1;
      continue;
    }

    if (ch == '}') {
      if (braceDepth > 0) {
        braceDepth -= 1;
      }
      if (braceDepth == 0) {
        appendTopChar('}');
        if (parenDepth == 0) {
          flushCurrent();
        }
      }
      i += 1;
      continue;
    }

    if (ch == ';' && braceDepth == 0 && parenDepth == 0) {
      if (current.isNotEmpty) {
        appendTopChar(';');
        flushCurrent();
      }
      i += 1;
      continue;
    }

    if (ch == '\n') {
      line += 1;
      if (braceDepth == 0) {
        appendTopChar(' ');
      }
      i += 1;
      continue;
    }

    if (braceDepth == 0) {
      appendTopChar(ch);
    }
    i += 1;
  }

  flushCurrent();

  return declarations;
}

String _stripLeadingAnnotations(String declaration) {
  String remaining = declaration.trimLeft();

  while (remaining.startsWith('@')) {
    int i = 1;
    while (i < remaining.length &&
        new RegExp('[A-Za-z0-9_.]').hasMatch(remaining[i])) {
      i += 1;
    }
    while (i < remaining.length && remaining[i].trim().isEmpty) {
      i += 1;
    }
    if (i < remaining.length && remaining[i] == '(') {
      int depth = 1;
      i += 1;
      while (i < remaining.length && depth > 0) {
        if (remaining[i] == '(') {
          depth += 1;
        } else if (remaining[i] == ')') {
          depth -= 1;
        }
        i += 1;
      }
    }
    remaining = remaining.substring(i).trimLeft();
  }

  return remaining;
}

List<String> findTopLevelDeclarationViolations({
  required String relPath,
  required String source,
}) {
  final List<String> violations = <String>[];

  for (final ({int line, String text}) decl in _extractTopLevelDeclarations(
    source,
  )) {
    final String cleaned = _stripLeadingAnnotations(decl.text);
    if (cleaned.isEmpty) {
      continue;
    }

    if (_allowedTopLevelDeclarationPattern.hasMatch(cleaned)) {
      continue;
    }

    if (relPath == 'main.dart' && _mainEntrypointPattern.hasMatch(cleaned)) {
      continue;
    }

    final String preview = cleaned.length > 80
        ? '${cleaned.substring(0, 80)}...'
        : cleaned;
    violations.add(
      '$relPath:${decl.line} declares top-level function or variable outside a class: "$preview"',
    );
  }

  return violations;
}

List<String> findMultiClassFileViolations({
  required String relPath,
  required String source,
}) {
  final List<({String name, String header, bool isSealed})> classes =
      <({String name, String header, bool isSealed})>[];

  for (final ({int line, String text}) decl in _extractTopLevelDeclarations(
    source,
  )) {
    final String cleaned = _stripLeadingAnnotations(decl.text);
    final RegExpMatch? match = _topLevelClassHeaderPattern.firstMatch(cleaned);
    if (match == null) {
      continue;
    }

    final String modifiers = match.group(1) ?? '';
    final String name = match.group(2)!;
    final String header = match.group(3) ?? '';
    final bool isSealed = new RegExp(r'\bsealed\b').hasMatch(modifiers);
    classes.add((name: name, header: header, isSealed: isSealed));
  }

  if (classes.length <= 1) {
    return const <String>[];
  }

  if (classes.length == 2) {
    final RegExp statefulWidgetPattern = new RegExp(
      r'\bextends\s+StatefulWidget\b',
    );
    bool isStatefulPair(
      ({String name, String header, bool isSealed}) widget,
      ({String name, String header, bool isSealed}) state,
    ) {
      return statefulWidgetPattern.hasMatch(widget.header) &&
          new RegExp(
            r'\bextends\s+State<\s*' + RegExp.escape(widget.name) + r'\s*>',
          ).hasMatch(state.header);
    }

    if (isStatefulPair(classes[0], classes[1]) ||
        isStatefulPair(classes[1], classes[0])) {
      return const <String>[];
    }
  }

  final List<({String name, String header, bool isSealed})> sealedClasses =
      classes
          .where(
            (({String name, String header, bool isSealed}) c) => c.isSealed,
          )
          .toList(growable: false);
  if (sealedClasses.isNotEmpty) {
    final Set<String> sealedNames = sealedClasses
        .map((({String name, String header, bool isSealed}) c) => c.name)
        .toSet();
    final List<String> roots = <String>[
      for (final ({String name, String header, bool isSealed}) sc
          in sealedClasses)
        if (!sealedNames.any(
          (String other) =>
              other != sc.name &&
              new RegExp(
                r'\b(?:extends|implements)\s+' + RegExp.escape(other) + r'\b',
              ).hasMatch(sc.header),
        ))
          sc.name,
    ];

    if (roots.length == 1) {
      final Set<String> reachable = <String>{roots.single};
      bool changed = true;
      while (changed) {
        changed = false;
        for (final ({String name, String header, bool isSealed}) c in classes) {
          if (reachable.contains(c.name)) {
            continue;
          }
          final bool linked = reachable.any(
            (String parent) => new RegExp(
              r'\b(?:extends|implements)\s+' + RegExp.escape(parent) + r'\b',
            ).hasMatch(c.header),
          );
          if (linked) {
            reachable.add(c.name);
            changed = true;
          }
        }
      }

      if (reachable.length == classes.length) {
        return const <String>[];
      }
    }
  }

  final String names = classes
      .map((({String name, String header, bool isSealed}) c) => c.name)
      .join(', ');

  final String message =
      '$relPath declares multiple classes ($names); keep strictly one class per file '
      '(only StatefulWidget+State pairs and single sealed hierarchies may share a file)';

  return <String>[message];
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
    expect(
      findUiPrivateClassViolations(
        relPath: 'ui/screens/auth/bad_screen.dart',
        source: '''
class BadScreen extends StatefulWidget {}
class _BadScreenState extends State<BadScreen> {}
class _InlineHelper extends StatelessWidget {}
''',
      ),
      hasLength(1),
    );
    expect(
      findUiPrivateClassViolations(
        relPath: 'ui/widgets/auth/bad_widget.dart',
        source: '''
class _FirstHelper extends StatelessWidget {}
class _SecondHelper extends StatelessWidget {}
''',
      ),
      hasLength(1),
    );
    expect(
      findUiPrivateClassViolations(
        relPath: 'ui/widgets/common/bad_common.dart',
        source: '''
class GoodPublic extends StatelessWidget {}
class _BundledPrivate extends StatelessWidget {}
''',
      ),
      hasLength(1),
    );
    expect(
      findUiPrivateClassViolations(
        relPath: 'ui/widgets/auth/good_stateful_part.dart',
        source: '''
class _GoodPart extends StatefulWidget {}
class _GoodPartState extends State<_GoodPart> {}
''',
      ),
      isEmpty,
    );
    expect(
      findDisallowedFilenameViolations(relPath: 'test/ui/fase1_ux_test.dart'),
      hasLength(1),
    );
    expect(
      findDisallowedFilenameViolations(
        relPath: 'test/ui/phase2_fixes_test.dart',
      ),
      hasLength(1),
    );
    expect(
      findDisallowedFilenameViolations(
        relPath: 'test/ui/widgets/kinetix_slide_to_confirm_test.dart',
      ),
      isEmpty,
    );
    expect(
      findTopLevelDeclarationViolations(
        relPath: 'core/formatting/bad_helper.dart',
        source: '''
const int badLimit = 42;
final String badLabel = 'x';
String formatBad(int n) => '\$n';
''',
      ),
      hasLength(3),
    );
    expect(
      findTopLevelDeclarationViolations(
        relPath: 'main.dart',
        source: '''
Future<void> main() => AppBootstrap.run();
''',
      ),
      isEmpty,
    );
    expect(
      findTopLevelDeclarationViolations(
        relPath: 'ui/previews/good_annotation.dart',
        source: '''
@InjectableInit()
final class GoodPreview {
  const GoodPreview();
  static void helper() {}
}
''',
      ),
      isEmpty,
    );
    expect(
      findMultiClassFileViolations(
        relPath: 'ui/widgets/common/bad_bundle.dart',
        source: '''
class FirstWidget extends StatelessWidget {}
class SecondWidget extends StatelessWidget {}
''',
      ),
      hasLength(1),
    );
    expect(
      findMultiClassFileViolations(
        relPath: 'core/result/bad_result.dart',
        source: '''
sealed class Result<T> {}
class Ok<T> extends Result<T> {}
class UnrelatedHelper {}
''',
      ),
      hasLength(1),
    );
    expect(
      findMultiClassFileViolations(
        relPath: 'ui/screens/good_stateful.dart',
        source: '''
class GoodScreen extends StatefulWidget {}
class _GoodScreenState
    extends State<GoodScreen> {}
''',
      ),
      isEmpty,
    );
    expect(
      findMultiClassFileViolations(
        relPath: 'state/good_state.dart',
        source: '''
sealed class GoodState {}
class GoodLoading extends GoodState {}
class GoodReady extends GoodState {}
''',
      ),
      isEmpty,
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

  test(
    'enforces one private class per UI part file and forbids private helper classes in screens',
    () {
      final Directory uiDir = new Directory('lib/ui');
      final List<String> violations = <String>[];

      for (final File file in _dartFiles(uiDir)) {
        final String rel = _relativeToLib(libDir, file);
        violations.addAll(
          findUiPrivateClassViolations(
            relPath: rel,
            source: file.readAsStringSync(),
          ),
        );
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test(
    'enforces domain-scoped English filenames across lib/, test/, and integration_test/',
    () {
      final List<String> violations = <String>[];

      for (final String rootName in <String>[
        'lib',
        'test',
        'integration_test',
      ]) {
        final Directory dir = new Directory(rootName);
        if (!dir.existsSync()) {
          continue;
        }

        for (final File file in _dartFiles(dir)) {
          final String rel = '$rootName/${_relativeToLib(dir, file)}';
          if (rel.startsWith('lib/generated/')) {
            continue;
          }

          violations.addAll(findDisallowedFilenameViolations(relPath: rel));
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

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
    'enforces abstract interface class for all implemented abstract contracts in lib/',
    () {
      final RegExp bareAbstractPattern = new RegExp(
        r'^abstract\s+class\s+(\w+)\b([^{]*)',
        multiLine: true,
      );
      final RegExp implementsClausePattern = new RegExp(
        r'\bimplements\s+([^{;]+)',
      );
      final RegExp identifierPattern = new RegExp(r'\b([A-Z]\w*)\b');

      final Set<String> implementedTypes = <String>{};
      final Map<String, String> bareAbstractContracts = <String, String>{};

      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        final String source = file.readAsStringSync();

        for (final RegExpMatch match in implementsClausePattern.allMatches(
          source,
        )) {
          final String clause = match.group(1) ?? '';
          for (final RegExpMatch idMatch in identifierPattern.allMatches(
            clause,
          )) {
            implementedTypes.add(idMatch.group(1)!);
          }
        }

        if (rel.startsWith('generated/')) {
          continue;
        }

        for (final RegExpMatch match in bareAbstractPattern.allMatches(
          source,
        )) {
          final String name = match.group(1)!;
          final String header = match.group(2) ?? '';
          if (header.contains('with _\$')) {
            continue;
          }
          bareAbstractContracts[name] = rel;
        }
      }

      final List<String> violations = <String>[
        for (final MapEntry<String, String> entry
            in bareAbstractContracts.entries)
          if (implementedTypes.contains(entry.key))
            '${entry.value} declares bare "abstract class ${entry.key}" even though it is implemented; use "abstract interface class ${entry.key}"',
      ];

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test(
    'enforces separate files for abstract interface contracts and their implementers in lib/',
    () {
      final RegExp interfacePattern = new RegExp(
        r'^abstract\s+interface\s+class\s+(\w+)\b',
        multiLine: true,
      );
      final RegExp classImplementsPattern = new RegExp(
        r'^(?:abstract\s+|final\s+|base\s+|sealed\s+)?class\s+(\w+)[^{]*\bimplements\s+([^{;]+)',
        multiLine: true,
      );

      final List<String> violations = <String>[];
      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        if (rel.startsWith('generated/')) {
          continue;
        }

        final String source = file.readAsStringSync();
        final List<String> interfaces = <String>[
          for (final RegExpMatch match in interfacePattern.allMatches(source))
            match.group(1)!,
        ];
        if (interfaces.isEmpty) {
          continue;
        }

        for (final RegExpMatch implMatch in classImplementsPattern.allMatches(
          source,
        )) {
          final String implName = implMatch.group(1)!;
          final String clause = implMatch.group(2) ?? '';
          for (final String iface in interfaces) {
            if (new RegExp(r'\b' + iface + r'\b').hasMatch(clause)) {
              violations.add(
                '$rel defines interface $iface and implementer $implName in the same file; split them into separate files',
              );
            }
          }
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test(
    'forbids top-level functions and variables outside classes across lib/',
    () {
      final List<String> violations = <String>[];

      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        if (rel.startsWith('generated/') || rel == 'di/injection.config.dart') {
          continue;
        }

        violations.addAll(
          findTopLevelDeclarationViolations(
            relPath: rel,
            source: file.readAsStringSync(),
          ),
        );
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test(
    'enforces strictly one class per file across lib/ (allowing StatefulWidget+State and sealed hierarchies)',
    () {
      final List<String> violations = <String>[];

      for (final File file in _dartFiles(libDir)) {
        final String rel = _relativeToLib(libDir, file);
        if (rel.startsWith('generated/') || rel == 'di/injection.config.dart') {
          continue;
        }

        violations.addAll(
          findMultiClassFileViolations(
            relPath: rel,
            source: file.readAsStringSync(),
          ),
        );
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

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
