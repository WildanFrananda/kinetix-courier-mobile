part of '../../screens/login_screen.dart';

class _LoginSubmitButton extends StatelessWidget {
  const _LoginSubmitButton({
    required this.awaitingCode,
    required this.submitting,
  });

  final bool awaitingCode;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final LoginViewModel vm = context.read<LoginViewModel>();
    final bool delayed = context.select<LoginViewModel, bool>(
      (LoginViewModel model) => model.delayed,
    );
    final String actionLabel = awaitingCode ? 'Verify' : 'Log in';
    final String loadingLabel = awaitingCode ? 'Verifying code' : 'Signing in';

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
