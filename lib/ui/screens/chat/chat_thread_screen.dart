import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_outgoing_status.dart';
import 'package:kinetix_courier/models/chat/chat_timeline_item.dart';
import 'package:kinetix_courier/state/chat/chat_thread_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_card_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_chat_bubble.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/chat/chat_thread_composer.dart';
part '../../widgets/chat/chat_thread_error_view.dart';
part '../../widgets/chat/chat_thread_header_subtitle.dart';
part '../../widgets/chat/chat_thread_message_list.dart';
part '../../widgets/chat/chat_thread_status_pill.dart';

class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key});

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _composerFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  bool _initializedItems = false;
  int _lastItemCount = 0;
  String? _lastTailKey;
  String? _liveAnnouncementText;

  @override
  void dispose() {
    _controller.dispose();
    _composerFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleTimelineUpdate(AppLocalizations l10n, ChatThreadLoaded loaded) {
    final List<ChatTimelineItem> items = loaded.items;
    final String? tailKey = items.isEmpty ? null : items.last.localKey;

    if (!_initializedItems) {
      _initializedItems = true;
      _lastItemCount = items.length;
      _lastTailKey = tailKey;

      return;
    }

    final bool appendedAtEnd =
        tailKey != null &&
        tailKey != _lastTailKey &&
        items.length >= _lastItemCount;
    _lastItemCount = items.length;
    _lastTailKey = tailKey;

    if (!appendedAtEnd) {
      return;
    }

    final ChatTimelineItem newest = items.last;
    if (!newest.isFromCourier) {
      _liveAnnouncementText = l10n.chatNewMessageAnnouncement(
        loaded.counterpartLabel,
        newest.body,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final double maxScroll = _scrollController.position.maxScrollExtent;
      final bool disableMotion = MediaQuery.disableAnimationsOf(context);
      if (disableMotion) {
        _scrollController.jumpTo(maxScroll);
      } else {
        unawaited(
          _scrollController.animateTo(
            maxScroll,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          ),
        );
      }
    });
  }

  void _handleSend(ChatThreadViewModel vm) {
    unawaited(vm.sendDraft());
    _composerFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ChatThreadViewModel vm = context.read<ChatThreadViewModel>();
    final ChatThreadUiState state = context
        .select<ChatThreadViewModel, ChatThreadUiState>(
          (ChatThreadViewModel model) => model.state,
        );
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;

    if (state case final ChatThreadLoaded loaded) {
      if (_controller.text != loaded.draftMessage) {
        _controller.value = TextEditingValue(
          text: loaded.draftMessage,
          selection: TextSelection.collapsed(
            offset: loaded.draftMessage.length,
          ),
        );
      }
      _handleTimelineUpdate(l10n, loaded);
    }

    final Widget? activeBanner = switch (state) {
      final ChatThreadLoaded loaded =>
        loaded.actionError != null
            ? StatusBanner(
                message: FailureMessageMapper.resolve(
                  l10n,
                  loaded.actionError!,
                ),
                liveRegion: true,
              )
            : loaded.connectionStatus == ChatConnectionStatus.reconnecting
            ? StatusBanner(
                message: l10n.chatConnectionNoticeReconnecting,
                tone: StatusBannerTone.warning,
                liveRegion: true,
              )
            : loaded.connectionStatus == ChatConnectionStatus.disconnected
            ? StatusBanner(
                message: loaded.connectionError != null
                    ? FailureMessageMapper.resolve(
                        l10n,
                        loaded.connectionError!,
                      )
                    : l10n.chatConnectionNoticeOffline,
                tone: StatusBannerTone.warning,
                liveRegion: true,
              )
            : null,
      _ => null,
    };

    final bool canPop = ModalRoute.of(context)?.canPop ?? false;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: canPop ? 0 : NavigationToolbar.kMiddleSpacing,
        toolbarHeight: largeText ? 84 : kToolbarHeight,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              state.counterpartLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleMedium,
            ),
            if (state case final ChatThreadLoaded loaded)
              _ChatThreadHeaderSubtitle(
                counterpartOnline: loaded.counterpartOnline,
                orderNumber: loaded.orderNumber,
              )
            else if (state.orderNumber != null)
              Text(
                l10n.chatOrderTag(state.orderNumber!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
          ],
        ),
        actions: largeText
            ? null
            : <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.34,
                      ),
                      child: _ChatThreadStatusPill(
                        status: state.connectionStatus,
                      ),
                    ),
                  ),
                ),
              ],
        bottom: largeText
            ? PreferredSize(
                preferredSize: const Size.fromHeight(44),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _ChatThreadStatusPill(
                      status: state.connectionStatus,
                    ),
                  ),
                ),
              )
            : null,
      ),
      body: switch (state) {
        ChatThreadLoading() => AdaptivePageBody(
          maxWidth: LayoutBreakpoints.contentMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                liveRegion: true,
                child: KinetixLinearLoader(
                  height: 3,
                  semanticsLabel: l10n.chatThreadLoadingSemantics,
                ),
              ),
              const SizedBox(height: 16),
              const KinetixCardSkeleton(lines: 2),
              const SizedBox(height: 12),
              const KinetixCardSkeleton(lines: 1),
            ],
          ),
        ),
        ChatThreadError(:final Failure failure) => _ChatThreadErrorView(
          failure: failure,
          onRetry: () => unawaited(vm.refresh()),
        ),
        final ChatThreadLoaded loaded => Column(
          children: <Widget>[
            if (_liveAnnouncementText != null)
              SizedBox(
                width: 1,
                height: 1,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: _liveAnnouncementText,
                  child: const SizedBox.shrink(),
                ),
              ),
            if (activeBanner != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: activeBanner,
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LayoutBreakpoints.contentMaxWidth,
                  ),
                  child: _ChatThreadMessageList(
                    scrollController: _scrollController,
                    counterpartLabel: loaded.counterpartLabel,
                    items: loaded.items,
                    hasEarlier: loaded.nextBefore != null,
                    loadingOlder: loaded.loadingOlder,
                    onLoadOlder: () => unawaited(vm.loadOlderMessages()),
                    onRetryItem: (String key) =>
                        unawaited(vm.retryMessage(key)),
                  ),
                ),
              ),
            ),
            _ChatThreadComposer(
              controller: _controller,
              focusNode: _composerFocusNode,
              validationError: loaded.validationError,
              canSend:
                  loaded.draftMessage.trim().isNotEmpty &&
                  loaded.connectionStatus != ChatConnectionStatus.disconnected,
              onChanged: vm.updateDraft,
              onSend: () => _handleSend(vm),
            ),
          ],
        ),
      },
    );
  }
}
