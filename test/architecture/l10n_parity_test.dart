import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';

Set<String> _extractPlaceholders(String template) {
  final RegExp topLevelPlural = new RegExp(r'^\{([a-zA-Z0-9_]+),\s*plural,');
  final RegExpMatch? pluralMatch = topLevelPlural.firstMatch(template);
  if (pluralMatch != null) {
    return <String>{pluralMatch.group(1)!};
  }

  final RegExp pattern = new RegExp(r'\{([a-zA-Z0-9_]+)\}');
  return pattern
      .allMatches(template)
      .map((RegExpMatch m) => m.group(1)!)
      .toSet();
}

void main() {
  test(
    'EN and ID ARB files have 100% key, non-empty, and placeholder parity',
    () {
      final Map<String, dynamic> enRaw =
          jsonDecode(new File('lib/l10n/app_en.arb').readAsStringSync())
              as Map<String, dynamic>;
      final Map<String, dynamic> idRaw =
          jsonDecode(new File('lib/l10n/app_id.arb').readAsStringSync())
              as Map<String, dynamic>;

      final Map<String, String> enEntries = <String, String>{
        for (final MapEntry<String, dynamic> entry in enRaw.entries)
          if (!entry.key.startsWith('@')) entry.key: entry.value as String,
      };
      final Map<String, String> idEntries = <String, String>{
        for (final MapEntry<String, dynamic> entry in idRaw.entries)
          if (!entry.key.startsWith('@')) entry.key: entry.value as String,
      };

      final Set<String> missingInId = enEntries.keys.toSet().difference(
        idEntries.keys.toSet(),
      );
      final Set<String> extraInId = idEntries.keys.toSet().difference(
        enEntries.keys.toSet(),
      );

      expect(
        missingInId,
        isEmpty,
        reason: 'Missing in app_id.arb: $missingInId',
      );
      expect(extraInId, isEmpty, reason: 'Extra in app_id.arb: $extraInId');

      for (final String key in enEntries.keys) {
        final String enValue = enEntries[key]!;
        final String idValue = idEntries[key]!;
        expect(enValue.trim(), isNotEmpty, reason: 'Empty EN value for $key');
        expect(idValue.trim(), isNotEmpty, reason: 'Empty ID value for $key');
        expect(
          _extractPlaceholders(idValue),
          _extractPlaceholders(enValue),
          reason: 'Placeholder mismatch for key "$key"',
        );
      }
    },
  );

  test('FailureMessageMapper resolves every Failure variant in EN and ID', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations id = lookupAppLocalizations(const Locale('id'));

    final List<Failure> samples = <Failure>[
      const NetworkFailure(),
      const TimeoutFailure(),
      for (final AuthFailureReason r in AuthFailureReason.values)
        new AuthFailure(reason: r),
      for (final String code in const <String>[
        'ahead_of_server_clock',
        'forbidden',
        'invalid_order_id',
        'invalid_photo_hash',
        'invalid_proof',
        'invalid_status',
        'invalid_telemetry',
        'invalid_transition',
        'no_active_job',
        'not_found',
        'pending_approval',
        'proof_unverifiable',
        'rate_limited',
        'signature_required',
        'unlinked',
        'custom_reason',
      ])
        new ChannelFailure(code),
      for (final PermissionFailureReason r in PermissionFailureReason.values)
        new PermissionFailure(reason: r),
      for (final PodPhotoFailureReason r in PodPhotoFailureReason.values)
        new PodPhotoFailure(reason: r),
      const PendingApprovalFailure(),
      const RegistrationIncompleteFailure(),
      for (final RefusedReason r in RefusedReason.values)
        new RefusedFailure(reason: r),
      for (final ServiceUnavailableReason r in ServiceUnavailableReason.values)
        new ServiceUnavailableFailure(reason: r),
      for (final UnreadableAnswerSource s in UnreadableAnswerSource.values)
        new UnreadableAnswerFailure(source: s),
      const UntrustedClientFailure(),
      for (final BotChallengeReason r in BotChallengeReason.values)
        new BotChallengeRequiredFailure(r),
      const BotChallengeUnavailableFailure(),
      const SignInDelayedFailure(Duration(seconds: 1)),
      const SignInDelayedFailure(Duration(seconds: 8)),
      for (final ChallengeSpentReason r in ChallengeSpentReason.values)
        new ChallengeSpentFailure(reason: r),
      const AdminAccountFailure(),
      const AppUpdateRequiredFailure(),
      const AppUpdateRequiredFailure(minimumVersion: '2.4.0'),
      for (final String code in const <String>[
        'NO_DELIVERIES',
        'ISSUED_TODAY',
        'FACTS_UNAVAILABLE',
        'COURIER_REQUIRED',
        'REGISTRY_UNAVAILABLE',
        'not_issued_yet',
        'no_credential',
        'not_a_request',
        'other_registry',
        'unknown_predicate',
        'insecure_answer',
        'holder_failed',
        'storage_failed',
        'UNKNOWN_CODE',
      ])
        new CredentialFailure(code),
      for (final ValidationReason r in ValidationReason.values)
        new ValidationFailure(r),
    ];

    for (final Failure failure in samples) {
      final String enMsg = FailureMessageMapper.resolve(en, failure);
      final String idMsg = FailureMessageMapper.resolve(id, failure);
      expect(enMsg.trim(), isNotEmpty, reason: 'Empty EN for $failure');
      expect(idMsg.trim(), isNotEmpty, reason: 'Empty ID for $failure');
      expect(enMsg, isNot(contains('{')), reason: 'Unexpanded EN placeholder');
      expect(idMsg, isNot(contains('{')), reason: 'Unexpanded ID placeholder');
    }
  });
}
