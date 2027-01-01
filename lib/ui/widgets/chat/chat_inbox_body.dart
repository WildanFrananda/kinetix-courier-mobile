import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';
import 'package:kinetix_courier/state/chat/chat_inbox_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_card_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_conversation_tile.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_pull_to_refresh.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_section_header.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:provider/provider.dart';

part 'chat_connection_pill.dart';
part 'chat_inbox_empty_view.dart';
part 'chat_inbox_error_view.dart';
part 'chat_inbox_loading_view.dart';

class ChatInboxBody extends StatelessWidget {
  const ChatInboxBody({super.key});

  String _formatTime(int epochMillis) {
    if (epochMillis <= 0) {
      return '';
    }

    final DateTime local = DateTime.fromMillisecondsSinceEpoch(
      epochMillis,
      isUtc: true,
    ).toLocal();
    final DateTime now = DateTime.now();
    final bool sameDay =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');
    if (sameDay) {
      return '$hh:$mm';
    }

    final String mo = local.month.toString().padLeft(2, '0');
    final String dd = local.day.toString().padLeft(2, '0');

    return '$dd/$mo $hh:$mm';
  }

  String _counterpartDisplay(
    AppLocalizations l10n,
    ChatConversation conversation,
  ) {
    final String id = conversation.counterpart.trim();
    final String shortId = id.length > 8 ? id.substring(0, 8) : id;

    return l10n.chatCounterpartFallback(shortId);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ChatInboxViewModel vm = context.read<ChatInboxViewModel>();
    final ChatInboxUiState state = context
        .select<ChatInboxViewModel, ChatInboxUiState>(
          (ChatInboxViewModel model) => model.state,
        );
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;

    return switch (state) {
      ChatInboxLoading(:final ChatConnectionStatus connectionStatus) =>
        _ChatInboxLoadingView(connectionStatus: connectionStatus),
      ChatInboxError(
        :final Failure failure,
        :final ChatConnectionStatus connectionStatus,
      ) =>
        _ChatInboxErrorView(
          failure: failure,
          connectionStatus: connectionStatus,
          onRetry: () => unawaited(vm.refresh()),
        ),
      ChatInboxLoaded(
        :final List<ChatConversation> conversations,
        :final ChatConnectionStatus connectionStatus,
        :final bool refreshing,
        :final Failure? inlineError,
      ) =>
        KinetixPullToRefresh(
          onRefresh: vm.refresh,
          pullLabel: l10n.commonPullToRefresh,
          releaseLabel: l10n.commonReleaseToRefresh,
          refreshingLabel: l10n.commonRefreshing,
          child: AdaptivePageBody(
            scrollKey: const PageStorageKey<String>('chat-inbox-scroll'),
            maxWidth: LayoutBreakpoints.contentMaxWidth,
            fillViewport: true,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (largeText) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: KinetixSectionHeader(
                          title: l10n.chatInboxConversationsHeading,
                          countBadge: conversations.isEmpty
                              ? null
                              : '${conversations.length}',
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.chatInboxRefreshTooltip,
                        onPressed: refreshing
                            ? null
                            : () => unawaited(vm.refresh()),
                        icon: const Icon(Icons.refresh, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _ChatConnectionPill(status: connectionStatus),
                  ),
                ] else
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: KinetixSectionHeader(
                          title: l10n.chatInboxConversationsHeading,
                          countBadge: conversations.isEmpty
                              ? null
                              : '${conversations.length}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: _ChatConnectionPill(status: connectionStatus),
                      ),
                      IconButton(
                        tooltip: l10n.chatInboxRefreshTooltip,
                        onPressed: refreshing
                            ? null
                            : () => unawaited(vm.refresh()),
                        icon: const Icon(Icons.refresh, size: 20),
                      ),
                    ],
                  ),
                if (refreshing) ...<Widget>[
                  const SizedBox(height: 10),
                  Semantics(
                    liveRegion: true,
                    child: KinetixLinearLoader(
                      height: 3,
                      semanticsLabel: l10n.chatInboxLoadingSemantics,
                    ),
                  ),
                ],
                if (inlineError != null) ...<Widget>[
                  const SizedBox(height: 12),
                  StatusBanner(
                    message: FailureMessageMapper.resolve(l10n, inlineError),
                    liveRegion: true,
                  ),
                ] else if (connectionStatus ==
                    ChatConnectionStatus.reconnecting) ...<Widget>[
                  const SizedBox(height: 12),
                  StatusBanner(
                    message: l10n.chatConnectionNoticeReconnecting,
                    tone: StatusBannerTone.warning,
                    liveRegion: true,
                  ),
                ] else if (connectionStatus ==
                    ChatConnectionStatus.disconnected) ...<Widget>[
                  const SizedBox(height: 12),
                  StatusBanner(
                    message: l10n.chatConnectionNoticeOffline,
                    tone: StatusBannerTone.warning,
                    liveRegion: true,
                  ),
                ],
                const SizedBox(height: 12),
                if (conversations.isEmpty)
                  const _ChatInboxEmptyView()
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (
                          int i = 0;
                          i < conversations.length;
                          i++
                        ) ...<Widget>[
                          Builder(
                            builder: (BuildContext context) {
                              final ChatConversation item = conversations[i];
                              final String counterpartLabel =
                                  _counterpartDisplay(l10n, item);
                              final String presence = item.counterpartOnline
                                  ? l10n.chatPresenceOnline
                                  : l10n.chatPresenceOffline;
                              final String preview =
                                  item.lastMessagePreview?.trim().isNotEmpty ==
                                      true
                                  ? item.lastMessagePreview!.trim()
                                  : l10n.chatNoMessagesYetPreview;

                              return KinetixConversationTile(
                                counterpartLabel: counterpartLabel,
                                previewText: preview,
                                timestampLabel: _formatTime(
                                  item.sortTimestampMillis,
                                ),
                                presenceLabel: presence,
                                counterpartOnline: item.counterpartOnline,
                                unreadCount: item.unreadCount,
                                orderTag: item.orderNumber != null
                                    ? l10n.chatOrderTag(item.orderNumber!)
                                    : null,
                                semanticsLabel: l10n
                                    .chatInboxConversationSemantics(
                                      counterpartLabel,
                                      presence,
                                      l10n.chatUnreadCountLabel(
                                        item.unreadCount,
                                      ),
                                      preview,
                                    ),
                                onTap: () => vm.openConversation(
                                  item,
                                  counterpartLabel: counterpartLabel,
                                ),
                              );
                            },
                          ),
                          if (i < conversations.length - 1)
                            const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
    };
  }
}
