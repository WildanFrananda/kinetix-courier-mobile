part of '../../screens/auth/register_screen.dart';

class _PasswordRuleRow extends StatelessWidget {
  const _PasswordRuleRow({
    required this.satisfied,
    required this.label,
    required this.successColor,
    required this.mutedColor,
  });

  final bool satisfied;
  final String label;
  final Color successColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Color color = satisfied ? successColor : mutedColor;
    final String status = satisfied
        ? l10n.registerPasswordRuleMet
        : l10n.registerPasswordRuleUnmet;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$label, $status',
      child: Row(
        children: <Widget>[
          Icon(
            satisfied ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
