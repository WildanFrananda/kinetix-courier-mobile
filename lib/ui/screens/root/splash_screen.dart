import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/viewmodels/root/splash_view_model.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<SplashViewModel>();
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const KinetixMark(size: 56),
              const SizedBox(height: 24),
              CircularProgressIndicator(
                semanticsLabel: l10n.splashLoadingSemantics,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
