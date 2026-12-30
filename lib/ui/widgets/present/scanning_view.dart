part of '../../screens/present_screen.dart';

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
    final double cameraHeight = min(
      MediaQuery.sizeOf(context).height * 0.45,
      360.0,
    ).clamp(200.0, 360.0).toDouble();

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Scan the code the verifier shows you.'),
          const SizedBox(height: 12),
          if (_manualEntry) ...<Widget>[
            TextField(
              key: const ValueKey<String>('manual-verifier-request'),
              controller: _manualController,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Verifier request link',
                hintText: 'kinetix-seal:present?v=1&…',
              ),
              onSubmitted: (_) => _submitManual(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _submitManual,
              child: const Text('Continue'),
            ),
          ] else
            Semantics(
              label: 'QR code camera scanner',
              hint:
                  'Point the camera at the verifier QR code, or enter the '
                  'request link manually below.',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: cameraHeight,
                  child: MobileScanner(
                    errorBuilder:
                        (
                          BuildContext context,
                          MobileScannerException error,
                        ) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: StatusBanner(
                                message:
                                    'Camera unavailable (${error.errorCode.name}). '
                                    'Use manual link entry below.',
                                tone: StatusBannerTone.warning,
                                liveRegion: true,
                              ),
                            ),
                          );
                        },
                    onDetect: (BarcodeCapture capture) {
                      final String? text = capture.barcodes.firstOrNull?.rawValue;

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
                  ? 'Scan QR code instead'
                  : 'Paste verifier link instead',
            ),
          ),
          if (widget.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: StatusBanner(
                message: widget.error!.message,
                liveRegion: true,
              ),
            ),
        ],
      ),
    );
  }
}
