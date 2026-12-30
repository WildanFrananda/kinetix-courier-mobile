part of '../../screens/auth/register_screen.dart';

class _RegisterSubmitButton extends StatelessWidget {
  const _RegisterSubmitButton({required this.submitting});

  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final RegisterViewModel vm = context.read<RegisterViewModel>();
    final bool delayed = context.select<RegisterViewModel, bool>(
      (RegisterViewModel model) => model.delayed,
    );

    return FilledButton(
      onPressed: submitting || delayed ? null : vm.submit,
      child: submitting
          ? KinetixDotsLoader(
              color: context.colorScheme.primary,
              semanticsLabel: l10n.registerSubmittingSemantics,
            )
          : Text(l10n.registerSubmitButton),
    );
  }
}
