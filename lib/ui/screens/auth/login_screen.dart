import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/state/auth/login_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_dialog_result.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/auth/login_status_feedback.dart';
part '../../widgets/auth/login_submit_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _codeController;
  late final FocusNode _emailFocus;
  late final FocusNode _passwordFocus;
  late final FocusNode _codeFocus;

  bool _obscurePassword = true;
  bool _wasTwoFactor = false;
  bool _turnstileDialogOpen = false;
  Uri? _shownChallengeUri;
  Timer? _codeExpiryTimer;
  int _codeSecondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    final LoginViewModel vm = context.read<LoginViewModel>();
    _emailController = TextEditingController(text: vm.email);
    _passwordController = TextEditingController(text: vm.password);
    _codeController = TextEditingController();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
    _codeFocus = FocusNode();
  }

  @override
  void dispose() {
    _codeExpiryTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _syncStepTransitions(LoginViewModel vm, LoginUiState state) {
    final bool isTwoFactor = state is LoginTwoFactor;
    if (isTwoFactor == _wasTwoFactor) {
      return;
    }

    _wasTwoFactor = isTwoFactor;
    _codeExpiryTimer?.cancel();
    _codeExpiryTimer = null;

    if (state is LoginTwoFactor && state.challenge.expiresIn > 0) {
      _codeSecondsRemaining = state.challenge.expiresIn;
      _codeExpiryTimer = new Timer.periodic(const Duration(seconds: 1), (
        Timer timer,
      ) {
        if (!mounted || _codeSecondsRemaining <= 1) {
          timer.cancel();
          if (mounted) {
            setState(() {
              _codeSecondsRemaining = 0;
            });
          }

          return;
        }

        setState(() {
          _codeSecondsRemaining--;
        });
      });
    } else {
      _codeSecondsRemaining = 0;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (isTwoFactor) {
        _codeController.clear();
        _codeFocus.requestFocus();
      } else {
        _emailController.text = vm.email;
        _passwordController.clear();
        _codeController.clear();
        _passwordFocus.requestFocus();
      }
    });
  }

  void _syncTurnstileDialog(LoginViewModel vm, Uri? challengeUri) {
    if (challengeUri == null) {
      if (!_turnstileDialogOpen) {
        _shownChallengeUri = null;
      }

      return;
    }

    if (_turnstileDialogOpen || _shownChallengeUri == challengeUri) {
      return;
    }

    _shownChallengeUri = challengeUri;
    _turnstileDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        _turnstileDialogOpen = false;

        return;
      }

      unawaited(_openTurnstileDialog(vm, challengeUri));
    });
  }

  Future<void> _openTurnstileDialog(LoginViewModel vm, Uri challengeUri) async {
    final TurnstileDialogResult result;
    try {
      result = await TurnstileChallengeDialog.show(
        context,
        challengeUri: challengeUri,
      );
    } finally {
      _turnstileDialogOpen = false;
      _shownChallengeUri = null;
    }

    if (!mounted) {
      return;
    }

    switch (result) {
      case TurnstileDialogToken(:final String token):
        _submitCredentials(vm, turnstileToken: token);
      case TurnstileDialogCancelled():
        vm.cancelBotChallenge();
      case TurnstileDialogFailed():
        vm.failBotChallenge();
    }
  }

  void _submitCredentials(LoginViewModel vm, {String? turnstileToken}) {
    vm
      ..setEmail(_emailController.text)
      ..setPassword(_passwordController.text);
    unawaited(vm.submit(turnstileToken: turnstileToken));
  }

  void _submitCode(LoginViewModel vm) {
    vm.setCode(_codeController.text);
    unawaited(vm.submitCode());
  }

  AppPreferencesViewModel? _maybePreferences(BuildContext context) {
    try {
      return context.read<AppPreferencesViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  String _formatCountdown(int seconds) {
    final int minutes = seconds ~/ 60;
    final int secs = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final LoginViewModel vm = context.read<LoginViewModel>();
    final AppPreferencesViewModel? prefs = _maybePreferences(context);
    final LoginUiState state = context.select<LoginViewModel, LoginUiState>(
      (LoginViewModel model) => model.state,
    );

    _syncStepTransitions(vm, state);

    final Uri? challengeUri = switch (state) {
      LoginCredentials(:final Uri? botChallengeUri) => botChallengeUri,
      LoginTwoFactor() => null,
    };
    _syncTurnstileDialog(vm, challengeUri);

    final bool awaitingCode = state is LoginTwoFactor;
    final bool submitting = switch (state) {
      LoginCredentials(:final bool submitting) => submitting,
      LoginTwoFactor(:final bool submitting) => submitting,
    };
    final Failure? staticError = switch (state) {
      LoginCredentials(:final Failure? error) => error,
      LoginTwoFactor(:final Failure? error) => error,
    };

    final String lang = Localizations.localeOf(
      context,
    ).languageCode.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.loginTitle),
        actions: <Widget>[
          if (prefs != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Tooltip(
                message: l10n.loginSwitchLanguageTooltip,
                child: Semantics(
                  button: true,
                  label: l10n.loginSwitchLanguageTooltip,
                  value: lang == 'id'
                      ? l10n.accountLanguageIndonesianFull
                      : l10n.accountLanguageEnglishFull,
                  excludeSemantics: true,
                  child: TextButton.icon(
                    onPressed: () => unawaited(
                      prefs.toggleLanguage(currentLanguageCode: lang),
                    ),
                    icon: const Icon(Icons.translate, size: 18),
                    label: Text(lang.toUpperCase()),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: AdaptivePageBody(
        centerVertically: true,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: KinetixMark(size: 42)),
              const SizedBox(height: 10),
              Semantics(
                header: true,
                child: Text(
                  l10n.appTitle,
                  style: context.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              if (!awaitingCode) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  l10n.loginSubtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (awaitingCode) ...<Widget>[
                        Text(
                          l10n.loginTwoFactorPrompt,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (_codeSecondsRemaining > 0) ...<Widget>[
                          const SizedBox(height: 8),
                          Center(
                            child: KinetixStatusPill(
                              label: l10n.loginCodeExpiresIn(
                                _formatCountdown(_codeSecondsRemaining),
                              ),
                              icon: Icons.timer_outlined,
                              tone: _codeSecondsRemaining <= 60
                                  ? KinetixTone.warning
                                  : KinetixTone.neutral,
                              compact: true,
                              tabular: true,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey<String>('two-factor-code'),
                          controller: _codeController,
                          focusNode: _codeFocus,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineSmall?.copyWith(
                            letterSpacing: 6,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                          autofillHints: const <String>[
                            AutofillHints.oneTimeCode,
                          ],
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          autocorrect: false,
                          maxLength: 6,
                          decoration: InputDecoration(
                            labelText: l10n.loginAuthCodeLabel,
                          ),
                          onChanged: vm.setCode,
                          onSubmitted: (_) => _submitCode(vm),
                        ),
                      ] else ...<Widget>[
                        TextField(
                          key: const ValueKey<String>('login-email'),
                          controller: _emailController,
                          focusNode: _emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.email],
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            labelText: l10n.loginEmailLabel,
                            prefixIcon: const Icon(Icons.mail_outline),
                          ),
                          onChanged: vm.setEmail,
                          onSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey<String>('login-password'),
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          autofillHints: const <String>[AutofillHints.password],
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            labelText: l10n.loginPasswordLabel,
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? l10n.commonShowPassword
                                  : l10n.commonHidePassword,
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          onChanged: vm.setPassword,
                          onSubmitted: (_) => _submitCredentials(vm),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _LoginStatusFeedback(staticError: staticError),
                      _LoginSubmitButton(
                        awaitingCode: awaitingCode,
                        submitting: submitting,
                        onSubmit: awaitingCode
                            ? () => _submitCode(vm)
                            : () => _submitCredentials(vm),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (awaitingCode)
                TextButton(
                  onPressed: submitting ? null : vm.cancelCode,
                  child: Text(l10n.loginSignInAgain),
                )
              else
                TextButton(
                  onPressed: submitting ? null : vm.navigateToRegister,
                  child: Text(l10n.loginGoToRegister),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
