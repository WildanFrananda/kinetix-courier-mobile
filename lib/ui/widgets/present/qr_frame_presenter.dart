part of '../../screens/present_screen.dart';

class _QrFramePresenter extends StatelessWidget {
  const _QrFramePresenter({required this.frames});

  final List<String> frames;

  @override
  Widget build(BuildContext context) {
    final PresentViewModel vm = context.read<PresentViewModel>();
    final (int frame, bool paused) = context
        .select<PresentViewModel, (int, bool)>(
          (PresentViewModel model) => switch (model.state) {
            PresentAnswering(:final int frame, :final bool paused) => (
              frame,
              paused,
            ),
            _ => (0, true),
          },
        );
    final int safeIndex = frames.isEmpty ? 0 : frame % frames.length;
    final KinetixSemanticColors semantic = context.semanticColors;
    final Size screen = MediaQuery.sizeOf(context);
    final double qrSize = min(
      min(screen.width - 64, screen.height * 0.45),
      320.0,
    ).clamp(180.0, 320.0).toDouble();

    return Column(
      children: <Widget>[
        Center(
          child: Semantics(
            label: frames.length > 1
                ? 'Verification QR code, frame ${safeIndex + 1} of '
                      '${frames.length}'
                : 'Verification QR code',
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: semantic.qrBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(
                    data: frames[safeIndex],
                    size: qrSize,
                    backgroundColor: semantic.qrBackground,
                    eyeStyle: QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: semantic.qrForeground,
                    ),
                    dataModuleStyle: QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: semantic.qrForeground,
                    ),
                    errorCorrectionLevel: QrErrorCorrectLevel.L,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (frames.length > 1) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'Frame ${safeIndex + 1} of ${frames.length}',
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              IconButton(
                tooltip: 'Previous frame',
                onPressed: vm.previousFrame,
                icon: const Icon(Icons.skip_previous),
              ),
              OutlinedButton.icon(
                onPressed: vm.togglePause,
                icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                label: Text(paused ? 'Resume' : 'Pause'),
              ),
              IconButton(
                tooltip: 'Next frame',
                onPressed: vm.nextFrame,
                icon: const Icon(Icons.skip_next),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
