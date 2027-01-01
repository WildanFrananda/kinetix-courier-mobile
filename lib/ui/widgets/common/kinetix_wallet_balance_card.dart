import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton_box.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';

class KinetixWalletBalanceCard extends StatelessWidget {
  const KinetixWalletBalanceCard({
    required this.sectionLabel,
    required this.availableLabel,
    required this.pendingLabel,
    required this.hiddenMask,
    required this.hideBalanceTooltip,
    required this.showBalanceTooltip,
    required this.balanceHiddenSemantics,
    required this.retryLabel,
    required this.loadingSemantics,
    required this.hidden,
    required this.loading,
    this.onToggleVisibility,
    this.availableFormatted,
    this.pendingFormatted,
    this.errorMessage,
    this.onRetry,
    super.key,
  });

  final String sectionLabel;
  final String availableLabel;
  final String pendingLabel;
  final String hiddenMask;
  final String hideBalanceTooltip;
  final String showBalanceTooltip;
  final String balanceHiddenSemantics;
  final String retryLabel;
  final String loadingSemantics;
  final bool hidden;
  final bool loading;
  final VoidCallback? onToggleVisibility;
  final String? availableFormatted;
  final String? pendingFormatted;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme text = context.textTheme;
    final bool hasBalance = availableFormatted != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const ExcludeSemantics(
                  child: KinetixIconBadge(
                    icon: Icons.account_balance_wallet_outlined,
                    tone: KinetixTone.accent,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          sectionLabel,
                          style: text.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      ExcludeSemantics(
                        excluding: hasBalance,
                        child: Text(
                          availableLabel,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasBalance && onToggleVisibility != null)
                  IconButton(
                    key: const ValueKey<String>('wallet-visibility-toggle'),
                    tooltip: hidden ? showBalanceTooltip : hideBalanceTooltip,
                    onPressed: onToggleVisibility,
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (loading && !hasBalance)
              Semantics(
                container: true,
                liveRegion: true,
                label: loadingSemantics,
                excludeSemantics: true,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    KinetixSkeletonBox(width: 164, height: 26),
                    SizedBox(height: 8),
                    KinetixSkeletonBox(width: 120, height: 14),
                  ],
                ),
              )
            else if (errorMessage != null && !hasBalance) ...<Widget>[
              StatusBanner(message: errorMessage!, liveRegion: true),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : onRetry,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(retryLabel),
                  ),
                ),
              ],
            ] else if (hasBalance) ...<Widget>[
              Semantics(
                container: true,
                excludeSemantics: true,
                label: hidden
                    ? '$availableLabel, $balanceHiddenSemantics'
                    : '$availableLabel, $availableFormatted',
                child: Text(
                  hidden ? hiddenMask : availableFormatted!,
                  key: const ValueKey<String>('wallet-available-amount'),
                  style: text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              if (pendingFormatted != null) ...<Widget>[
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 8),
                MergeSemantics(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        pendingLabel,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Semantics(
                        label: hidden ? balanceHiddenSemantics : null,
                        excludeSemantics: hidden,
                        child: Text(
                          hidden ? hiddenMask : pendingFormatted!,
                          key: const ValueKey<String>('wallet-pending-amount'),
                          style: text.labelMedium?.copyWith(
                            color: context.semanticColors.warning,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (errorMessage != null && onRetry != null) ...<Widget>[
                const SizedBox(height: 8),
                StatusBanner(
                  message: errorMessage!,
                  tone: StatusBannerTone.warning,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : onRetry,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(retryLabel),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
