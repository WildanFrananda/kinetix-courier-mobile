import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixCopyButton extends StatefulWidget {
  const KinetixCopyButton({
    required this.value,
    required this.tooltip,
    required this.copiedMessage,
    super.key,
  });

  final String value;
  final String tooltip;
  final String copiedMessage;

  @override
  State<KinetixCopyButton> createState() => _KinetixCopyButtonState();
}

class _KinetixCopyButtonState extends State<KinetixCopyButton> {
  Timer? _resetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    unawaited(HapticFeedback.selectionClick());

    if (!mounted) {
      return;
    }

    _resetTimer?.cancel();
    setState(() {
      _copied = true;
    });
    _resetTimer = new Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.copiedMessage),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final KinetixSemanticColors semantic = context.semanticColors;

    return IconButton(
      tooltip: widget.tooltip,
      onPressed: () => unawaited(_copy(context)),
      color: _copied ? semantic.success : context.colorScheme.onSurfaceVariant,
      icon: Icon(_copied ? Icons.check : Icons.copy_outlined, size: 18),
    );
  }
}
