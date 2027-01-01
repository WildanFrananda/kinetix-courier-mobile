part of '../../screens/tracking/tracking_screen.dart';

class _DutyControlCard extends StatelessWidget {
  const _DutyControlCard();

  Future<void> _handleToggle(
    BuildContext context,
    TrackingViewModel vm,
    bool currentlyOnDuty,
    int activeOrderCount,
  ) async {
    if (currentlyOnDuty && activeOrderCount > 0) {
      final AppLocalizations l10n = context.l10n;
      final bool confirmed = await KinetixConfirmDialog.show(
        context,
        title: l10n.confirmOffDutyTitle,
        body: l10n.confirmOffDutyActiveBody,
        confirmLabel: l10n.confirmOffDutyAction,
        cancelLabel: l10n.commonCancel,
        icon: Icons.power_settings_new,
        tone: KinetixTone.warning,
      );
      if (!confirmed) {
        return;
      }
    }

    await vm.toggleDuty();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (
      bool onDuty,
      int activeCount,
    ) = context.select<TrackingViewModel, (bool, int)>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final bool onDuty, :final List<Order> activeOrders) => (
          onDuty,
          activeOrders.length,
        ),
        _ => (false, 0),
      },
    );
    final ColorScheme scheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
      child: Material(
        color: onDuty
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(
          borderRadius: KinetixShapes.mediumRadius,
          side: BorderSide(
            color: onDuty
                ? scheme.primary.withValues(alpha: 0.4)
                : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          shape: KinetixShapes.medium,
          title: Text(
            l10n.trackingOnDutyTitle,
            style: context.textTheme.titleMedium,
          ),
          subtitle: Text(
            onDuty
                ? l10n.trackingOnDutySubtitleActive
                : l10n.trackingOnDutySubtitleInactive,
            style: context.textTheme.bodySmall?.copyWith(
              color: onDuty
                  ? scheme.onSurface.withValues(alpha: 0.85)
                  : scheme.onSurfaceVariant,
            ),
          ),
          value: onDuty,
          onChanged: (_) =>
              unawaited(_handleToggle(context, vm, onDuty, activeCount)),
        ),
      ),
    );
  }
}
