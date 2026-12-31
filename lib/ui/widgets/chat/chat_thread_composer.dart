part of '../../screens/chat/chat_thread_screen.dart';

class _ChatThreadComposer extends StatelessWidget {
  const _ChatThreadComposer({
    required this.controller,
    required this.focusNode,
    required this.canSend,
    required this.onChanged,
    required this.onSend,
    this.validationError,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool canSend;
  final Failure? validationError;
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final String? errorText = validationError != null
        ? FailureMessageMapper.resolve(l10n, validationError!)
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LayoutBreakpoints.contentMaxWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: CallbackShortcuts(
                      bindings: <ShortcutActivator, VoidCallback>{
                        const SingleActivator(LogicalKeyboardKey.enter): () {
                          if (canSend) {
                            onSend();
                          }
                        },
                      },
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onChanged: onChanged,
                        onSubmitted: (_) {
                          if (canSend) {
                            onSend();
                          }
                        },
                        decoration: InputDecoration(
                          hintText: l10n.chatComposerHint,
                          errorText: errorText,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: IconButton.filled(
                      tooltip: l10n.chatSendTooltip,
                      onPressed: canSend ? onSend : null,
                      style: IconButton.styleFrom(shape: KinetixShapes.large),
                      icon: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
