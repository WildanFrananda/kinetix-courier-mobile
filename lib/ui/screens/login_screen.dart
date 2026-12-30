import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/state/login_ui_state.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/login_view_model.dart';
import 'package:provider/provider.dart';

part '../widgets/auth/login_status_feedback.dart';
part '../widgets/auth/login_submit_button.dart';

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
  Uri? _shownChallengeUri;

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
      _shownChallengeUri = null;

      return;
    }

    if (_shownChallengeUri == challengeUri) {
      return;
    }

    _shownChallengeUri = challengeUri;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      unawaited(_openTurnstileDialog(vm, challengeUri));
    });
  }

  Future<void> _openTurnstileDialog(
    LoginViewModel vm,
    Uri challengeUri,
  ) async {
    final TurnstileDialogResult result = await showTurnstileChallengeDialog(
      context,
      challengeUri: challengeUri,
    );

    if (!mounted) {
      return;
    }

    _shownChallengeUri = null;

    switch (result) {
      case TurnstileDialogToken(:final String token):
        unawaited(vm.submit(turnstileToken: token));
      case TurnstileDialogCancelled():
        vm.cancelBotChallenge();
      case TurnstileDialogFailed():
        vm.failBotChallenge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final LoginViewModel vm = context.read<LoginViewModel>();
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
    final String? staticError = switch (state) {
      LoginCredentials(:final String? error) => error,
      LoginTwoFactor(:final String? error) => error,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Driver Login')),
      body: AdaptivePageBody(
        centerVertically: true,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'Kinetix Courier',
                  style: context.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              if (awaitingCode) ...<Widget>[
                const Text(
                  'Enter the six-digit code from your authenticator app.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey<String>('two-factor-code'),
                  controller: _codeController,
                  focusNode: _codeFocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.oneTimeCode],
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  autocorrect: false,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Authentication code',
                  ),
                  onChanged: vm.setCode,
                  onSubmitted: (_) => unawaited(vm.submitCode()),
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
                  decoration: const InputDecoration(labelText: 'Email'),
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
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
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
                  onSubmitted: (_) => unawaited(vm.submit()),
                ),
              ],
              const SizedBox(height: 20),
              _LoginStatusFeedback(staticError: staticError),
              _LoginSubmitButton(
                awaitingCode: awaitingCode,
                submitting: submitting,
              ),
              const SizedBox(height: 8),
              if (awaitingCode)
                TextButton(
                  onPressed: submitting ? null : vm.cancelCode,
                  child: const Text('Sign in again'),
                )
              else
                TextButton(
                  onPressed: submitting ? null : vm.navigateToRegister,
                  child: const Text("Don't have an account? Register"),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
