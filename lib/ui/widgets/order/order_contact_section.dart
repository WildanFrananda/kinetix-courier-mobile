part of '../../screens/order/order_screen.dart';

class _OrderContactSection extends StatelessWidget {
  const _OrderContactSection({required this.vm, required this.showing});

  final OrderViewModel vm;
  final OrderShowing showing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Order order = showing.order;
    final bool hasMerchant =
        order.merchantPrincipalId != null &&
        order.merchantPrincipalId!.trim().isNotEmpty;
    final bool hasBuyer =
        order.customerPrincipalId != null &&
        order.customerPrincipalId!.trim().isNotEmpty;
    if ((!hasMerchant && !hasBuyer) || order.status == OrderStatus.cancelled) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 16),
        KinetixSectionHeader(title: l10n.orderContactHeading),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    if (hasMerchant)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: OutlinedButton.icon(
                          onPressed: showing.openingChat
                              ? null
                              : () => unawaited(
                                  vm.openMerchantChat(
                                    fallbackLabel:
                                        l10n.chatCounterpartDefaultMerchant,
                                  ),
                                ),
                          icon: const Icon(Icons.storefront_outlined, size: 18),
                          label: Text(l10n.orderChatMerchantButton),
                        ),
                      ),
                    if (hasBuyer)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: OutlinedButton.icon(
                          onPressed: showing.openingChat
                              ? null
                              : () => unawaited(
                                  vm.openBuyerChat(
                                    fallbackLabel:
                                        l10n.chatCounterpartDefaultBuyer,
                                  ),
                                ),
                          icon: const Icon(Icons.person_outline, size: 18),
                          label: Text(l10n.orderChatBuyerButton),
                        ),
                      ),
                  ],
                ),
                if (showing.openingChat)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: Center(
                        child: KinetixDotsLoader(
                          semanticsLabel: l10n.orderOpeningChatSemantics,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
