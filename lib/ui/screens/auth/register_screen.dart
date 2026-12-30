import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/state/auth/register_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/auth/register_status_feedback.dart';
part '../../widgets/auth/register_submit_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final FocusNode _nameFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _phoneFocus;
  late final FocusNode _passwordFocus;
  late final FocusNode _plateFocus;
  late final FocusNode _capacityFocus;

  bool _obscurePassword = true;
  Uri? _shownChallengeUri;

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();
    _emailFocus = FocusNode();
    _phoneFocus = FocusNode();
    _passwordFocus = FocusNode();
    _plateFocus = FocusNode();
    _capacityFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _plateFocus.dispose();
    _capacityFocus.dispose();
    super.dispose();
  }

  void _syncTurnstileDialog(RegisterViewModel vm, Uri? challengeUri) {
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
    RegisterViewModel vm,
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
    final AppLocalizations l10n = context.l10n;
    final RegisterViewModel vm = context.read<RegisterViewModel>();
    final RegisterUiState state = context
        .select<RegisterViewModel, RegisterUiState>(
          (RegisterViewModel model) => model.state,
        );

    final Uri? challengeUri = switch (state) {
      RegisterEditing(:final Uri? botChallengeUri) => botChallengeUri,
      RegisterSubmitted() => null,
    };
    _syncTurnstileDialog(vm, challengeUri);

    final bool submitting = switch (state) {
      RegisterEditing(:final bool submitting) => submitting,
      RegisterSubmitted() => false,
    };
    final Failure? staticError = switch (state) {
      RegisterEditing(:final Failure? error) => error,
      RegisterSubmitted() => null,
    };
    final bool submitted = state is RegisterSubmitted;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: AdaptivePageBody(
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  l10n.registerHeading,
                  style: context.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.registerSectionAccount,
                          style: context.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        focusNode: _nameFocus,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const <String>[AutofillHints.name],
                        decoration: InputDecoration(
                          labelText: l10n.registerFullNameLabel,
                        ),
                        onChanged: vm.setName,
                        onSubmitted: (_) => _emailFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        focusNode: _emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.email],
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          labelText: l10n.loginEmailLabel,
                        ),
                        onChanged: vm.setEmail,
                        onSubmitted: (_) => _phoneFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        focusNode: _phoneFocus,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.telephoneNumber,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.registerPhoneLabel,
                          helperText: l10n.registerPhoneHelper,
                        ),
                        onChanged: vm.setPhone,
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        focusNode: _passwordFocus,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.newPassword,
                        ],
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          labelText: l10n.loginPasswordLabel,
                          helperText: l10n.registerPasswordHelper,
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
                        onSubmitted: (_) => _plateFocus.requestFocus(),
                      ),
                    ],
                  ),
                ),
              ),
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
                          l10n.registerSectionVehicle,
                          style: context.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        focusNode: _plateFocus,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.registerVehiclePlateLabel,
                        ),
                        onChanged: vm.setVehiclePlate,
                        onSubmitted: (_) => _capacityFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        focusNode: _capacityFocus,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.registerCapacityLabel,
                          helperText: l10n.registerCapacityHelper,
                        ),
                        onChanged: vm.setCapacityKg,
                        onSubmitted: (_) => unawaited(vm.submit()),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _RegisterStatusFeedback(
                staticError: staticError,
                submitted: submitted,
              ),
              _RegisterSubmitButton(submitting: submitting),
              const SizedBox(height: 10),
              TextButton(
                onPressed: submitting ? null : vm.backToLogin,
                child: Text(l10n.registerBackToLogin),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
