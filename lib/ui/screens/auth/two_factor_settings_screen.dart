import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/models/auth/two_factor_setup.dart';
import 'package:kinetix_courier/state/auth/two_factor_settings_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_copyable_detail_row.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/auth/two_factor_settings_view_model.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

part '../../widgets/auth/two_factor_setup_qr_card.dart';
part '../../widgets/auth/two_factor_status_card.dart';

class TwoFactorSettingsScreen extends StatefulWidget {
  const TwoFactorSettingsScreen({super.key});

  @override
  State<TwoFactorSettingsScreen> createState() =>
      _TwoFactorSettingsScreenState();
}

class _TwoFactorSettingsScreenState extends State<TwoFactorSettingsScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  bool _obscurePassword = true;
  TwoFactorActionFeedback? _lastClearedFeedback;

  @override
  void dispose() {
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _syncAfterFeedback(TwoFactorActionFeedback? feedback) {
    if (feedback == null || feedback == _lastClearedFeedback) {
      return;
    }

    _lastClearedFeedback = feedback;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _passwordController.clear();
      _codeController.clear();
    });
  }

  void _syncInputs(TwoFactorSettingsViewModel vm) {
    vm
      ..setPassword(_passwordController.text)
      ..setCode(_codeController.text);
  }

  Future<void> _submitGenerate(TwoFactorSettingsViewModel vm) async {
    _syncInputs(vm);
    await vm.requestSetup();
  }

  Future<void> _submitEnable(TwoFactorSettingsViewModel vm) async {
    _syncInputs(vm);
    await vm.confirmEnable();
  }

  Future<void> _submitDisable(TwoFactorSettingsViewModel vm) async {
    _syncInputs(vm);
    await vm.confirmDisable();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final TwoFactorSettingsViewModel vm = context
        .read<TwoFactorSettingsViewModel>();
    final (TwoFactorSettingsState state, bool canSubmit) = context
        .select<TwoFactorSettingsViewModel, (TwoFactorSettingsState, bool)>(
          (TwoFactorSettingsViewModel model) => (model.state, model.canSubmit),
        );

    _syncAfterFeedback(state.feedback);

    final TwoFactorSetup? setup = state.pendingSetup;
    final String? feedbackMessage = switch (state.feedback) {
      null => null,
      TwoFactorActionFeedback.enabled => l10n.twoFactorEnabledFeedback,
      TwoFactorActionFeedback.disabled => l10n.twoFactorDisabledFeedback,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.twoFactorSettingsTitle)),
      body: Column(
        children: <Widget>[
          if (state.submitting)
            const ExcludeSemantics(child: KinetixLinearLoader(height: 3)),
          Expanded(
            child: AdaptivePageBody(
              maxWidth: LayoutBreakpoints.contentMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (feedbackMessage != null) ...<Widget>[
                    StatusBanner(
                      message: feedbackMessage,
                      tone: StatusBannerTone.success,
                      liveRegion: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (state.error != null) ...<Widget>[
                    StatusBanner(
                      message: FailureMessageMapper.resolve(l10n, state.error!),
                      liveRegion: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _TwoFactorStatusCard(
                    email: state.email,
                    isTwoFactorEnabled: state.isTwoFactorEnabled,
                  ),
                  const SizedBox(height: 14),
                  if (state.isTwoFactorEnabled)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.twoFactorDisableHeading,
                                style: context.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.twoFactorDisableHint,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              key: const ValueKey<String>(
                                'two-factor-password-input',
                              ),
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              enabled: !state.submitting,
                              autofillHints: const <String>[
                                AutofillHints.password,
                              ],
                              textInputAction: TextInputAction.next,
                              onChanged: vm.setPassword,
                              decoration: InputDecoration(
                                labelText: l10n.twoFactorCurrentPasswordLabel,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? l10n.commonShowPassword
                                      : l10n.commonHidePassword,
                                  onPressed: state.submitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              key: const ValueKey<String>(
                                'two-factor-code-input',
                              ),
                              controller: _codeController,
                              enabled: !state.submitting,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              autofillHints: const <String>[
                                AutofillHints.oneTimeCode,
                              ],
                              textInputAction: TextInputAction.done,
                              onChanged: vm.setCode,
                              onSubmitted: (_) => unawaited(_submitDisable(vm)),
                              decoration: InputDecoration(
                                labelText: l10n.twoFactorCodeInputLabel,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              key: const ValueKey<String>(
                                'two-factor-disable-button',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: scheme.error,
                                side: BorderSide(color: scheme.error),
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: canSubmit
                                  ? () => unawaited(_submitDisable(vm))
                                  : null,
                              child: state.submitting
                                  ? Semantics(
                                      container: true,
                                      liveRegion: true,
                                      child: KinetixDotsLoader(
                                        color: scheme.error,
                                        semanticsLabel:
                                            l10n.twoFactorDisablingSemantics,
                                      ),
                                    )
                                  : Text(l10n.twoFactorDisableButton),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (setup == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.twoFactorStartHeading,
                                style: context.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.twoFactorStartHint,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              key: const ValueKey<String>(
                                'two-factor-password-input',
                              ),
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              enabled: !state.submitting,
                              autofillHints: const <String>[
                                AutofillHints.password,
                              ],
                              textInputAction: TextInputAction.done,
                              onChanged: vm.setPassword,
                              onSubmitted: (_) =>
                                  unawaited(_submitGenerate(vm)),
                              decoration: InputDecoration(
                                labelText: l10n.twoFactorCurrentPasswordLabel,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? l10n.commonShowPassword
                                      : l10n.commonHidePassword,
                                  onPressed: state.submitting
                                      ? null
                                      : () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              key: const ValueKey<String>(
                                'two-factor-generate-button',
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: canSubmit
                                  ? () => unawaited(_submitGenerate(vm))
                                  : null,
                              child: state.submitting
                                  ? Semantics(
                                      container: true,
                                      liveRegion: true,
                                      child: KinetixDotsLoader(
                                        color: scheme.primary,
                                        semanticsLabel:
                                            l10n.twoFactorGeneratingSemantics,
                                      ),
                                    )
                                  : Text(l10n.twoFactorGenerateKeyButton),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...<Widget>[
                    StatusBanner(
                      message: l10n.twoFactorKeyReadyAnnouncement,
                      tone: StatusBannerTone.info,
                      liveRegion: true,
                    ),
                    const SizedBox(height: 12),
                    _TwoFactorSetupQrCard(setup: setup),
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.twoFactorVerifyHeading,
                                style: context.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              key: const ValueKey<String>(
                                'two-factor-code-input',
                              ),
                              controller: _codeController,
                              enabled: !state.submitting,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              autofillHints: const <String>[
                                AutofillHints.oneTimeCode,
                              ],
                              textInputAction: TextInputAction.done,
                              onChanged: vm.setCode,
                              onSubmitted: (_) => unawaited(_submitEnable(vm)),
                              decoration: InputDecoration(
                                labelText: l10n.twoFactorCodeInputLabel,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              key: const ValueKey<String>(
                                'two-factor-enable-button',
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: canSubmit
                                  ? () => unawaited(_submitEnable(vm))
                                  : null,
                              child: state.submitting
                                  ? Semantics(
                                      container: true,
                                      liveRegion: true,
                                      child: KinetixDotsLoader(
                                        color: scheme.primary,
                                        semanticsLabel:
                                            l10n.twoFactorEnablingSemantics,
                                      ),
                                    )
                                  : Text(l10n.twoFactorEnableButton),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: state.submitting
                                  ? null
                                  : () {
                                      _codeController.clear();
                                      vm.cancelPendingSetup();
                                    },
                              child: Text(l10n.twoFactorStartOverButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
