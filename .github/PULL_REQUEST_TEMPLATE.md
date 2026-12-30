## Summary

- What changed and why:

## Verification Checklist

- [ ] `fvm dart format --output=none --set-exit-if-changed lib test integration_test` passes
- [ ] `fvm flutter analyze` passes with 0 issues
- [ ] `fvm flutter test` passes (including `architecture_and_layout_gate_test`, `l10n_parity_test`, `dto_contract_decode_test`)
- [ ] `fvm flutter test integration_test -d flutter-tester` passes
- [ ] All generated outputs (`*.freezed.dart`, `*.g.dart`, `l10n`) live under `lib/generated/`
- [ ] EN (`lib/l10n/app_en.arb`) and ID (`lib/l10n/app_id.arb`) translations stay at 100% key/placeholder parity
