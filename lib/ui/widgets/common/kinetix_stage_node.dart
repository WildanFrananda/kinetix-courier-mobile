part of 'kinetix_stage_stepper.dart';

class _StageNode extends StatelessWidget {
  const _StageNode({
    required this.completed,
    required this.active,
    required this.successColor,
    required this.onSuccessColor,
    required this.accentColor,
    required this.mutedBorder,
  });

  final bool completed;
  final bool active;
  final Color successColor;
  final Color onSuccessColor;
  final Color accentColor;
  final Color mutedBorder;

  @override
  Widget build(BuildContext context) {
    if (completed) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: successColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 20,
            child: Icon(Icons.check, size: 14, color: onSuccessColor),
          ),
        ),
      );
    }

    if (active) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 20,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 11),
              ),
            ),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: mutedBorder, width: 1.5),
        ),
        child: const SizedBox.square(dimension: 16),
      ),
    );
  }
}
