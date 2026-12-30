part of '../../screens/credential/present_screen.dart';

class _Scanning extends StatefulWidget {
  const _Scanning({required this.error, required this.onScanned});

  final Failure? error;
  final ValueChanged<String> onScanned;

  @override
  State<_Scanning> createState() => _ScanningState();
}

class _ScanningState extends State<_Scanning> {
  late final TextEditingController _manualController;
  bool _manualEntry = false;

  @override
  void initState() {
    super.initState();
    _manualController = TextEditingController();
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _submitManual() {
    final String value = _manualController.text.trim();
    if (value.isNotEmpty) {
      widget.onScanned(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final double cameraHeight = min(
      MediaQuery.sizeOf(context).height * 0.45,
      360.0,
    ).clamp(200.0, 360.0).toDouble();

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.presentScanPrompt),
          const SizedBox(height: 12),
          if (_manualEntry) ...<Widget>[
            TextField(
              key: const ValueKey<String>('manual-verifier-request'),
              controller: _manualController,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.presentManualLinkLabel,
                hintText: l10n.presentManualLinkHint,
              ),
              onSubmitted: (_) => _submitManual(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _submitManual,
              child: Text(l10n.commonContinue),
            ),
          ] else
            Semantics(
              label: l10n.presentCameraSemanticsLabel,
              hint: l10n.presentCameraSemanticsHint,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: cameraHeight,
                  child: MobileScanner(
                    errorBuilder:
                        (BuildContext context, MobileScannerException error) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: StatusBanner(
                                message: l10n.presentCameraUnavailable(
                                  error.errorCode.name,
                                ),
                                tone: StatusBannerTone.warning,
                                liveRegion: true,
                              ),
                            ),
                          );
                        },
                    onDetect: (BarcodeCapture capture) {
                      final String? text =
                          capture.barcodes.firstOrNull?.rawValue;

                      if (text != null) {
                        widget.onScanned(text);
                      }
                    },
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _manualEntry = !_manualEntry;
              });
            },
            icon: Icon(_manualEntry ? Icons.qr_code_scanner : Icons.link),
            label: Text(
              _manualEntry
                  ? l10n.presentSwitchToScan
                  : l10n.presentSwitchToManual,
            ),
          ),
          if (widget.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: StatusBanner(
                message: FailureMessageMapper.resolve(l10n, widget.error!),
                liveRegion: true,
              ),
            ),
        ],
      ),
    );
  }
}
