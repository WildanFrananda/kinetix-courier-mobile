part of '../../app.dart';

class _RouterHost extends StatelessWidget {
  const _RouterHost({required this.root});

  final AppRootViewModel root;

  @override
  Widget build(BuildContext context) {
    final AppRouterState router = context.watch<AppRouterState>();
    const AppRouteMapper mapper = AppRouteMapper();
    final List<AppRoute> stack = router.stack;
    final bool needsHolderRuntime = stack.any(
      (AppRoute route) => route is CredentialRoute || route is PresentRoute,
    );

    return PopScope(
      canPop: stack.length <= 1,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          router.pop();
        }
      },
      child: Stack(
        children: <Widget>[
          Navigator(
            pages: <Page<dynamic>>[
              for (final AppRoute route in stack) mapper.toPage(route),
            ],
            onDidRemovePage: (Page<dynamic> page) => router.pop(),
          ),
          if (needsHolderRuntime)
            Positioned(
              left: 0,
              top: 0,
              child: HolderRuntimeView(controller: root.holderController),
            ),
        ],
      ),
    );
  }
}
