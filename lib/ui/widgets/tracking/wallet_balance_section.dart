part of '../../screens/tracking/tracking_screen.dart';

class _WalletBalanceSection extends StatelessWidget {
  const _WalletBalanceSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final AppPreferencesViewModel? prefsVm = _AccountTab._maybePreferences(
      context,
    );
    final (DriverWallet? wallet, bool loading, Failure? error) = context
        .select<TrackingViewModel, (DriverWallet?, bool, Failure?)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final DriverWallet? driverWallet,
              :final bool loadingWallet,
              :final Failure? walletError,
            ) =>
              (driverWallet, loadingWallet, walletError),
            _ => (null, false, null),
          },
        );

    if (wallet == null && !loading && error == null) {
      return const SizedBox.shrink();
    }

    final bool hidden = prefsVm?.hideWalletBalance ?? false;
    final String? available = wallet == null
        ? null
        : MoneyFormatter.formatMinorOrZero(
            wallet.availableMinor,
            currency: wallet.currency,
          );
    final String? pending = wallet != null && wallet.pendingMinor > 0
        ? MoneyFormatter.formatMinorOrZero(
            wallet.pendingMinor,
            currency: wallet.currency,
          )
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: KinetixWalletBalanceCard(
        sectionLabel: l10n.walletSectionLabel,
        availableLabel: l10n.walletAvailableLabel,
        pendingLabel: l10n.walletPendingLabel,
        hiddenMask: l10n.walletHiddenMask,
        hideBalanceTooltip: l10n.walletHideBalanceTooltip,
        showBalanceTooltip: l10n.walletShowBalanceTooltip,
        balanceHiddenSemantics: l10n.walletBalanceHiddenSemantics,
        retryLabel: l10n.walletRetryAction,
        loadingSemantics: l10n.walletLoadingSemantics,
        hidden: hidden,
        loading: loading,
        availableFormatted: available,
        pendingFormatted: pending,
        errorMessage: error == null
            ? null
            : FailureMessageMapper.resolve(l10n, error),
        onToggleVisibility: prefsVm == null
            ? null
            : () => unawaited(prefsVm.toggleWalletBalanceVisibility()),
        onRetry: () => unawaited(vm.refreshWallet()),
      ),
    );
  }
}
