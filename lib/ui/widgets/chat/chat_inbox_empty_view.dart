part of 'chat_inbox_body.dart';

class _ChatInboxEmptyView extends StatelessWidget {
  const _ChatInboxEmptyView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const KinetixIconBadge(
              icon: Icons.forum_outlined,
              tone: KinetixTone.accent,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.chatInboxEmptyTitle,
              textAlign: TextAlign.center,
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.chatInboxEmptyBody,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
