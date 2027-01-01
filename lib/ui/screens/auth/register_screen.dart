import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/state/auth/register_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_dialog_result.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/auth/register_password_rule_row.dart';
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
  late final TextEditingController _capacityController;

  bool _obscurePassword = true;
  bool _turnstileDialogOpen = false;
  String _passwordInput = '';
  int? _selectedCapacityPreset;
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
    _capacityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _plateFocus.dispose();
    _capacityFocus.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _applyCapacityPreset(RegisterViewModel vm, int kg) {
    final String value = '$kg';
    setState(() {
      _selectedCapacityPreset = kg;
      _capacityController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    });
    vm.setCapacityKg(value);
  }

  void _syncTurnstileDialog(RegisterViewModel vm, Uri? challengeUri) {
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

  Future<void> _openTurnstileDialog(
    RegisterViewModel vm,
    Uri challengeUri,
  ) async {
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
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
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
    final bool hasMinLength = _passwordInput.length >= 12;
    final bool withinMaxBytes =
        _passwordInput.isNotEmpty && utf8.encode(_passwordInput).length <= 72;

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
                        onChanged: (String value) {
                          setState(() {
                            _passwordInput = value;
                          });
                          vm.setPassword(value);
                        },
                        onSubmitted: (_) => _plateFocus.requestFocus(),
                      ),
                      if (_passwordInput.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        _PasswordRuleRow(
                          satisfied: hasMinLength,
                          label: l10n.registerPasswordRuleMin,
                          successColor: semantic.success,
                          mutedColor: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 4),
                        _PasswordRuleRow(
                          satisfied: withinMaxBytes,
                          label: l10n.registerPasswordRuleMax,
                          successColor: semantic.success,
                          mutedColor: scheme.onSurfaceVariant,
                        ),
                      ],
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
                      Text(
                        l10n.registerVehiclePresetsLabel,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          ChoiceChip(
                            label: Text(l10n.registerPresetMotorcycle),
                            selected: _selectedCapacityPreset == 20,
                            onSelected: (_) => _applyCapacityPreset(vm, 20),
                          ),
                          ChoiceChip(
                            label: Text(l10n.registerPresetCar),
                            selected: _selectedCapacityPreset == 150,
                            onSelected: (_) => _applyCapacityPreset(vm, 150),
                          ),
                          ChoiceChip(
                            label: Text(l10n.registerPresetVan),
                            selected: _selectedCapacityPreset == 800,
                            onSelected: (_) => _applyCapacityPreset(vm, 800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _capacityController,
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
                        onChanged: (String value) {
                          if (_selectedCapacityPreset != null &&
                              value != '$_selectedCapacityPreset') {
                            setState(() {
                              _selectedCapacityPreset = null;
                            });
                          }
                          vm.setCapacityKg(value);
                        },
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
