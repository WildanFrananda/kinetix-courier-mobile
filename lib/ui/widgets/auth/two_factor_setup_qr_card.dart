part of '../../screens/auth/two_factor_settings_screen.dart';

class _TwoFactorSetupQrCard extends StatelessWidget {
  const _TwoFactorSetupQrCard({required this.setup});

  final TwoFactorSetup setup;

  static String _formatSecret(String secret) {
    final String compact = secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < compact.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(compact[i]);
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.twoFactorScanHeading,
                style: context.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.twoFactorScanInstruction,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Semantics(
                container: true,
                image: true,
                excludeSemantics: true,
                label: l10n.twoFactorQrSemanticsLabel,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: semantic.qrBackground,
                    borderRadius: KinetixShapes.mediumRadius,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: RepaintBoundary(
                      child: QrImageView(
                        key: const ValueKey<String>('two-factor-qr-image'),
                        data: setup.qrCodeUrl,
                        size: 196,
                        backgroundColor: semantic.qrBackground,
                        eyeStyle: QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: semantic.qrForeground,
                        ),
                        dataModuleStyle: QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: semantic.qrForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            KinetixCopyableDetailRow(
              label: l10n.twoFactorManualKeyLabel,
              value: _formatSecret(setup.secret),
              copyValue: setup.secret,
              copyTooltip: l10n.copyFieldTooltip(l10n.twoFactorManualKeyLabel),
              copiedMessage: l10n.orderCopiedToast,
              tabularValue: true,
              emphasizeValue: true,
            ),
          ],
        ),
      ),
    );
  }
}
