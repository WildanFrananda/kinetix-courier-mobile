part of '../../screens/tracking/tracking_screen.dart';

class _AccountTab extends StatelessWidget {
  const _AccountTab({required this.onRequestSignOut});

  final VoidCallback onRequestSignOut;

  static AppPreferencesViewModel? _maybePreferences(BuildContext context) {
    try {
      return context.watch<AppPreferencesViewModel>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final AppPreferencesViewModel? prefsVm = _maybePreferences(context);
    final ColorScheme scheme = context.colorScheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final (
      CurrentUser? user,
      DriverProfile? profile,
      bool loading,
      Failure? error,
      NotificationPermissionStatus notificationPermission,
      PushRegistrationStatus pushStatus,
    ) = context
        .select<
          TrackingViewModel,
          (
            CurrentUser?,
            DriverProfile?,
            bool,
            Failure?,
            NotificationPermissionStatus,
            PushRegistrationStatus,
          )
        >(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final CurrentUser? accountUser,
              :final DriverProfile? driverProfile,
              :final bool loadingAccount,
              :final Failure? accountError,
              :final NotificationPermissionStatus notificationPermissionStatus,
              :final PushRegistrationStatus pushRegistrationStatus,
            ) =>
              (
                accountUser,
                driverProfile,
                loadingAccount,
                accountError,
                notificationPermissionStatus,
                pushRegistrationStatus,
              ),
            _ => (
              null,
              null,
              false,
              null,
              NotificationPermissionStatus.granted,
              PushRegistrationStatus.unregistered,
            ),
          },
        );

    final (
      String notifBadgeLabel,
      KinetixTone notifBadgeTone,
      IconData notifBadgeIcon,
    ) = switch (true) {
      true
          when notificationPermission != NotificationPermissionStatus.granted =>
        (
          l10n.accountNotificationsBadgeOff,
          KinetixTone.warning,
          Icons.notifications_off_outlined,
        ),
      true when pushStatus == PushRegistrationStatus.verificationPending => (
        l10n.accountNotificationsBadgeVerifying,
        KinetixTone.warning,
        Icons.hourglass_top,
      ),
      true when pushStatus == PushRegistrationStatus.registered => (
        l10n.accountNotificationsBadgeOn,
        KinetixTone.success,
        Icons.check,
      ),
      _ => (
        l10n.accountNotificationsBadgeNeedsSync,
        KinetixTone.neutral,
        Icons.sync_outlined,
      ),
    };
    final bool stackNotifBadge =
        scale >= 1.4 || MediaQuery.sizeOf(context).width < 360;

    return KinetixPullToRefresh(
      onRefresh: () => vm.loadAccountProfile(force: true),
      pullLabel: l10n.commonPullToRefresh,
      releaseLabel: l10n.commonReleaseToRefresh,
      refreshingLabel: l10n.commonRefreshing,
      child: AdaptivePageBody(
        scrollKey: const PageStorageKey<String>('tracking-account-scroll'),
        maxWidth: LayoutBreakpoints.contentMaxWidth,
        fillViewport: true,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _WalletBalanceSection(),
            if (error != null) ...<Widget>[
              StatusBanner(
                message: FailureMessageMapper.resolve(l10n, error),
                liveRegion: true,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: loading
                    ? null
                    : () => unawaited(vm.loadAccountProfile(force: true)),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.commonTryAgain),
              ),
              const SizedBox(height: 14),
            ],
            if (loading && user == null && profile == null) ...<Widget>[
              Semantics(
                container: true,
                liveRegion: true,
                excludeSemantics: true,
                label: l10n.accountLoadingSemantics,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    KinetixCardSkeleton(lines: 2),
                    SizedBox(height: 12),
                    KinetixCardSkeleton(lines: 2),
                  ],
                ),
              ),
            ] else ...<Widget>[
              if (user != null) ...<Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.accountSectionProfile,
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 4),
                        KinetixCopyableDetailRow(
                          label: l10n.accountFieldEmail,
                          value: user.email,
                          copyTooltip: l10n.copyFieldTooltip(
                            l10n.accountFieldEmail,
                          ),
                          copiedMessage: l10n.orderCopiedToast,
                          emphasizeValue: true,
                        ),
                        const Divider(height: 1),
                        MergeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: scale >= 1.4
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.accountFieldTwoFactor,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      KinetixStatusPill(
                                        label: user.isTwoFactorEnabled
                                            ? l10n.accountTwoFactorEnabled
                                            : l10n.accountTwoFactorDisabled,
                                        tone: user.isTwoFactorEnabled
                                            ? KinetixTone.success
                                            : KinetixTone.warning,
                                        icon: user.isTwoFactorEnabled
                                            ? Icons.verified_user_outlined
                                            : Icons.shield_outlined,
                                        compact: true,
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Flexible(
                                        child: Text(
                                          l10n.accountFieldTwoFactor,
                                          style: context.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      KinetixStatusPill(
                                        label: user.isTwoFactorEnabled
                                            ? l10n.accountTwoFactorEnabled
                                            : l10n.accountTwoFactorDisabled,
                                        tone: user.isTwoFactorEnabled
                                            ? KinetixTone.success
                                            : KinetixTone.warning,
                                        icon: user.isTwoFactorEnabled
                                            ? Icons.verified_user_outlined
                                            : Icons.shield_outlined,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const ValueKey<String>(
                                'account-manage-two-factor-button',
                              ),
                              onPressed: vm.openTwoFactorSettings,
                              icon: const Icon(
                                Icons.security_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.accountManageTwoFactorButton),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (profile != null) ...<Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.accountSectionVehicle,
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ResponsiveKeyValueRow(
                          label: l10n.accountFieldVehiclePlate,
                          value: profile.vehiclePlate,
                          tabularValue: true,
                          emphasizeValue: true,
                        ),
                        const Divider(height: 1),
                        ResponsiveKeyValueRow(
                          label: l10n.accountFieldCapacity,
                          value: l10n.orderWeightValue(profile.capacityKg),
                          tabularValue: true,
                        ),
                        const Divider(height: 1),
                        MergeSemantics(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: scale >= 1.4
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.accountFieldStanding,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      KinetixStatusPill(
                                        label: l10n.accountStandingApproved,
                                        tone: KinetixTone.success,
                                        icon: Icons.check,
                                        compact: true,
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Flexible(
                                        child: Text(
                                          l10n.accountFieldStanding,
                                          style: context.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      KinetixStatusPill(
                                        label: l10n.accountStandingApproved,
                                        tone: KinetixTone.success,
                                        icon: Icons.check,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
            if (prefsVm != null) ...<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.accountSectionPreferences,
                          style: context.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.accountPreferenceTheme,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (scale >= 1.25 ||
                          MediaQuery.sizeOf(context).width < 360)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            ChoiceChip(
                              label: Text(l10n.accountThemeSystem),
                              selected:
                                  prefsVm.theme == AppThemePreference.system,
                              onSelected: (_) => unawaited(
                                prefsVm.setTheme(AppThemePreference.system),
                              ),
                            ),
                            ChoiceChip(
                              label: Text(l10n.accountThemeLight),
                              selected:
                                  prefsVm.theme == AppThemePreference.light,
                              onSelected: (_) => unawaited(
                                prefsVm.setTheme(AppThemePreference.light),
                              ),
                            ),
                            ChoiceChip(
                              label: Text(l10n.accountThemeDark),
                              selected:
                                  prefsVm.theme == AppThemePreference.dark,
                              onSelected: (_) => unawaited(
                                prefsVm.setTheme(AppThemePreference.dark),
                              ),
                            ),
                          ],
                        )
                      else
                        SegmentedButton<AppThemePreference>(
                          showSelectedIcon: true,
                          segments: <ButtonSegment<AppThemePreference>>[
                            ButtonSegment<AppThemePreference>(
                              value: AppThemePreference.system,
                              label: Text(l10n.accountThemeSystem),
                            ),
                            ButtonSegment<AppThemePreference>(
                              value: AppThemePreference.light,
                              label: Text(l10n.accountThemeLight),
                            ),
                            ButtonSegment<AppThemePreference>(
                              value: AppThemePreference.dark,
                              label: Text(l10n.accountThemeDark),
                            ),
                          ],
                          selected: <AppThemePreference>{prefsVm.theme},
                          onSelectionChanged: (Set<AppThemePreference> next) {
                            if (next.isNotEmpty) {
                              unawaited(prefsVm.setTheme(next.first));
                            }
                          },
                        ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.accountPreferenceLanguage,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (scale >= 1.25 ||
                          MediaQuery.sizeOf(context).width < 360)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            ChoiceChip(
                              label: Text(l10n.accountLanguageSystem),
                              selected:
                                  prefsVm.locale == AppLocalePreference.system,
                              onSelected: (_) => unawaited(
                                prefsVm.setLocale(AppLocalePreference.system),
                              ),
                            ),
                            ChoiceChip(
                              label: Text(l10n.accountLanguageEnglishFull),
                              selected:
                                  prefsVm.locale == AppLocalePreference.en,
                              onSelected: (_) => unawaited(
                                prefsVm.setLocale(AppLocalePreference.en),
                              ),
                            ),
                            ChoiceChip(
                              label: Text(l10n.accountLanguageIndonesianFull),
                              selected:
                                  prefsVm.locale == AppLocalePreference.id,
                              onSelected: (_) => unawaited(
                                prefsVm.setLocale(AppLocalePreference.id),
                              ),
                            ),
                          ],
                        )
                      else
                        SegmentedButton<AppLocalePreference>(
                          showSelectedIcon: true,
                          segments: <ButtonSegment<AppLocalePreference>>[
                            ButtonSegment<AppLocalePreference>(
                              value: AppLocalePreference.system,
                              label: Text(l10n.accountLanguageSystem),
                            ),
                            ButtonSegment<AppLocalePreference>(
                              value: AppLocalePreference.en,
                              label: Semantics(
                                label: l10n.accountLanguageEnglishFull,
                                excludeSemantics: true,
                                child: Text(l10n.accountLanguageEn),
                              ),
                            ),
                            ButtonSegment<AppLocalePreference>(
                              value: AppLocalePreference.id,
                              label: Semantics(
                                label: l10n.accountLanguageIndonesianFull,
                                excludeSemantics: true,
                                child: Text(l10n.accountLanguageId),
                              ),
                            ),
                          ],
                          selected: <AppLocalePreference>{prefsVm.locale},
                          onSelectionChanged: (Set<AppLocalePreference> next) {
                            if (next.isNotEmpty) {
                              unawaited(prefsVm.setLocale(next.first));
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ListTile(
                    leading: const ExcludeSemantics(
                      child: Icon(Icons.verified_outlined),
                    ),
                    title: Text(l10n.accountCredentialTileTitle),
                    subtitle: Text(l10n.accountCredentialTileSubtitle),
                    trailing: const ExcludeSemantics(
                      child: Icon(Icons.chevron_right),
                    ),
                    onTap: vm.openCredential,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const ValueKey<String>('account-notifications-tile'),
                    leading: const ExcludeSemantics(
                      child: Icon(Icons.notifications_outlined),
                    ),
                    title: Text(l10n.accountNotificationsTileTitle),
                    subtitle: stackNotifBadge
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(l10n.accountNotificationsTileSubtitle),
                              const SizedBox(height: 6),
                              KinetixStatusPill(
                                label: notifBadgeLabel,
                                tone: notifBadgeTone,
                                icon: notifBadgeIcon,
                                compact: true,
                              ),
                            ],
                          )
                        : Text(l10n.accountNotificationsTileSubtitle),
                    trailing: stackNotifBadge
                        ? const ExcludeSemantics(
                            child: Icon(Icons.chevron_right),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              KinetixStatusPill(
                                label: notifBadgeLabel,
                                tone: notifBadgeTone,
                                icon: notifBadgeIcon,
                                compact: true,
                              ),
                              const SizedBox(width: 4),
                              const ExcludeSemantics(
                                child: Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                    onTap: vm.openNotificationSettings,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const ExcludeSemantics(
                      child: Icon(Icons.settings_outlined),
                    ),
                    title: Text(l10n.accountPermissionsTileTitle),
                    subtitle: Text(l10n.accountPermissionsTileSubtitle),
                    trailing: const ExcludeSemantics(
                      child: Icon(Icons.chevron_right),
                    ),
                    onTap: () => unawaited(vm.openSettings()),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ResponsiveKeyValueRow(
                      label: l10n.accountAppVersionLabel,
                      value: AppConfig.appVersion,
                      tabularValue: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error),
              ),
              onPressed: onRequestSignOut,
              icon: const Icon(Icons.logout, size: 18),
              label: Text(l10n.accountSignOutButton),
            ),
          ],
        ),
      ),
    );
  }
}
