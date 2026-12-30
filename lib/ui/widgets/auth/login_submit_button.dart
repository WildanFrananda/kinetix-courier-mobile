part of '../../screens/auth/login_screen.dart';

class _LoginSubmitButton extends StatelessWidget {
  const _LoginSubmitButton({
    required this.awaitingCode,
    required this.submitting,
    required this.onSubmit,
  });

  final bool awaitingCode;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool delayed = context.select<LoginViewModel, bool>(
      (LoginViewModel model) => model.delayed,
    );
    final String actionLabel = awaitingCode
        ? l10n.loginSubmitVerify
        : l10n.loginSubmitLogIn;
    final String loadingLabel = awaitingCode
        ? l10n.loginLoadingVerify
        : l10n.loginLoadingSignIn;

    return FilledButton(
      onPressed: submitting || delayed ? null : onSubmit,
      child: submitting
          ? KinetixDotsLoader(
              color: context.colorScheme.primary,
              semanticsLabel: loadingLabel,
            )
          : Text(actionLabel),
    );
  }
}
