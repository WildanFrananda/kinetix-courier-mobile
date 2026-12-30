part of '../../screens/auth/login_screen.dart';

class _LoginSubmitButton extends StatelessWidget {
  const _LoginSubmitButton({
    required this.awaitingCode,
    required this.submitting,
  });

  final bool awaitingCode;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final LoginViewModel vm = context.read<LoginViewModel>();
    final bool delayed = context.select<LoginViewModel, bool>(
      (LoginViewModel model) => model.delayed,
    );
    final String actionLabel = awaitingCode
        ? l10n.loginSubmitVerify
        : l10n.loginSubmitLogIn;
    final String loadingLabel = awaitingCode
        ? l10n.loginLoadingVerify
        : l10n.loginLoadingSignIn;

    return Semantics(
      label: submitting ? loadingLabel : null,
      child: FilledButton(
        onPressed: submitting || delayed
            ? null
            : awaitingCode
            ? vm.submitCode
            : vm.submit,
        child: submitting
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: loadingLabel,
                ),
              )
            : Text(actionLabel),
      ),
    );
  }
}
