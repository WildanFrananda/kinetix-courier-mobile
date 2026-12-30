part of '../../screens/register_screen.dart';

class _RegisterSubmitButton extends StatelessWidget {
  const _RegisterSubmitButton({required this.submitting});

  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final RegisterViewModel vm = context.read<RegisterViewModel>();
    final bool delayed = context.select<RegisterViewModel, bool>(
      (RegisterViewModel model) => model.delayed,
    );

    return Semantics(
      label: submitting ? 'Submitting registration' : null,
      child: FilledButton(
        onPressed: submitting || delayed ? null : vm.submit,
        child: submitting
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: 'Submitting registration',
                ),
              )
            : const Text('Submit Registration'),
      ),
    );
  }
}
