import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/config/app_config_check.dart';
import 'package:kinetix_courier/core/config/dev_env.dart';
import 'package:kinetix_courier/core/config/prod_env.dart';
import 'package:kinetix_courier/core/config/turnstile_config.dart';

Map<String, String> _parseDotEnv(String content) {
  final Map<String, String> result = <String, String>{};
  for (final String rawLine in content.split('\n')) {
    final String line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    final int sep = line.indexOf('=');
    if (sep > 0) {
      result[line.substring(0, sep).trim()] = line.substring(sep + 1).trim();
    }
  }
  return result;
}

void main() {
  const Map<String, String> firebase = <String, String>{
    'FIREBASE_PROJECT_ID': 'kinetix-test',
    'FIREBASE_MESSAGING_SENDER_ID': '123456789012',
    'FIREBASE_API_KEY_ANDROID': 'android-key',
    'FIREBASE_APP_ID_ANDROID': '1:123456789012:android:abc',
    'FIREBASE_API_KEY_IOS': 'ios-key',
    'FIREBASE_APP_ID_IOS': '1:123456789012:ios:def',
  };

  List<String> check(
    String httpBase,
    String wsBase, {
    String mqttBase = 'mqtts://edge.example:8883',
    Map<String, String> firebaseDefines = firebase,
    String provider = 'attestation',
    bool releaseBuild = true,
  }) => AppConfigCheck.problems(
    httpBase: httpBase,
    wsBase: wsBase,
    mqttBase: mqttBase,
    firebase: firebaseDefines,
    appCheckProvider: provider,
    releaseBuild: releaseBuild,
  );

  test('an app built without the edge address refuses to start', () {
    final List<String> problems = check('', '', mqttBase: '');

    expect(problems, hasLength(3));
    expect(problems[0], contains('HTTP_BASE is not set'));
    expect(problems[1], contains('WS_BASE is not set'));
    expect(problems[2], contains('MQTT_BASE is not set'));
  });

  test('the edge over TLS passes', () {
    expect(
      check(
        'https://edge.example',
        'wss://edge.example:8443',
        mqttBase: 'mqtts://edge.example:8883',
      ),
      isEmpty,
    );
  });

  test('cleartext is refused for all bases', () {
    final List<String> problems = check(
      'http://10.0.2.2:8000',
      'ws://10.0.2.2:4000',
      mqttBase: 'mqtt://10.0.2.2:1883',
    );

    expect(problems, hasLength(3));
    expect(problems, everyElement(contains('no cleartext')));
  });

  for (final String base in <String>[
    'https://edge.example/',
    'https://edge.example/api',
    'https://edge.example?x=1',
    'https://user:secret@edge.example',
  ]) {
    test('$base is refused: a base names the edge only', () {
      expect(check(base, 'wss://edge.example'), hasLength(1));
    });
  }

  test('a value that is not a URL is refused', () {
    expect(
      check('edge.example', 'wss://edge.example').single,
      contains('absolute'),
    );
  });

  for (final String name in firebase.keys) {
    test('an app built without $name refuses to start', () {
      final List<String> problems = check(
        'https://edge.example',
        'wss://edge.example',
        firebaseDefines: <String, String>{...firebase, name: ''},
      );

      expect(problems.single, contains('$name is not set'));
    });
  }

  test('the messaging sender id must be the project number', () {
    final List<String> problems = check(
      'https://edge.example',
      'wss://edge.example',
      firebaseDefines: <String, String>{
        ...firebase,
        'FIREBASE_MESSAGING_SENDER_ID': 'kinetix-test',
      },
    );

    expect(problems.single, contains('project number'));
  });

  test('a release build never starts with the debug provider', () {
    final List<String> problems = check(
      'https://edge.example',
      'wss://edge.example',
      provider: 'debug',
    );

    expect(problems.single, contains('release build never uses'));
  });

  test('a debug build may use the debug provider', () {
    expect(
      check(
        'https://edge.example',
        'wss://edge.example',
        provider: 'debug',
        releaseBuild: false,
      ),
      isEmpty,
    );
  });

  for (final String provider in <String>['', 'play_integrity']) {
    test('APP_CHECK_PROVIDER "$provider" is refused', () {
      expect(
        check(
          'https://edge.example',
          'wss://edge.example',
          provider: provider,
        ).single,
        contains('attestation or debug'),
      );
    });
  }

  final Map<String, bool> envTemplates = <String, bool>{
    '.env.prod.example': true,
    '.env.dev.example': false,
  };

  for (final MapEntry<String, bool> template in envTemplates.entries) {
    test(
      '${template.key} names everything, and only the Firebase values are left for the console',
      () {
        final Map<String, String> values = _parseDotEnv(
          new File(template.key).readAsStringSync(),
        );
        final Map<String, String> firebaseValues = <String, String>{
          for (final String name in firebase.keys) name: values[name] ?? '',
        };

        final List<String> problems = check(
          values['HTTP_BASE'] ?? '',
          values['WS_BASE'] ?? '',
          mqttBase: values['MQTT_BASE'] ?? '',
          firebaseDefines: firebaseValues,
          provider: values['APP_CHECK_PROVIDER'] ?? '',
          releaseBuild: template.value,
        );

        expect(values.keys, containsAll(firebase.keys));
        expect(
          problems,
          hasLength(
            firebaseValues.values.where((String v) => v.isEmpty).length,
          ),
        );
        expect(problems, everyElement(contains('Firebase console')));
      },
    );
  }

  test(
    'Envied stores all env values XOR-obfuscated with zero plaintext leaks',
    () {
      expect(AppConfig.httpBase, startsWith('https://'));
      expect(AppConfig.wsBase, startsWith('wss://'));
      expect(AppConfig.mqttBase, startsWith('mqtts://'));
      expect(DevEnv.appCheckProvider, 'debug');
      expect(ProdEnv.appCheckProvider, 'attestation');

      for (final String generatedPath in const <String>[
        'lib/generated/core/config/dev_env.g.dart',
        'lib/generated/core/config/prod_env.g.dart',
      ]) {
        final String generated = new File(generatedPath).readAsStringSync();
        expect(generated, contains('_enviedkey'));
        expect(generated, contains('_envieddata'));
        expect(generated, isNot(contains(DevEnv.httpBase)));
        expect(generated, isNot(contains(ProdEnv.httpBase)));
        expect(generated, isNot(contains(DevEnv.mqttBase)));
        expect(generated, isNot(contains(ProdEnv.mqttBase)));
        if (DevEnv.firebaseApiKeyAndroid.isNotEmpty) {
          expect(generated, isNot(contains(DevEnv.firebaseApiKeyAndroid)));
        }
        if (ProdEnv.firebaseApiKeyAndroid.isNotEmpty) {
          expect(generated, isNot(contains(ProdEnv.firebaseApiKeyAndroid)));
        }
      }
    },
  );

  test(
    'TurnstileConfig resolves hosted challenge URI and rejects unsafe paths',
    () {
      const TurnstileConfig config = TurnstileConfig(
        baseUrl: 'https://edge.example',
      );
      expect(
        config.resolveChallengeUri()?.toString(),
        'https://edge.example/api/v1/edge/turnstile/challenge',
      );
      expect(
        config
            .resolveChallengeUri('/api/v1/edge/turnstile/challenge')
            ?.toString(),
        'https://edge.example/api/v1/edge/turnstile/challenge',
      );
      expect(config.resolveChallengeUri('//evil.example/x'), isNull);
      expect(config.resolveChallengeUri('https://evil.example/x'), isNull);
      expect(config.resolveChallengeUri('/api/../evil'), isNull);
      expect(
        const TurnstileConfig(
          baseUrl: 'http://edge.example',
        ).resolveChallengeUri(),
        isNull,
      );
    },
  );
}
