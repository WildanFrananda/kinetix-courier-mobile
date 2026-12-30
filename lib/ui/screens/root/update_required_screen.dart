import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';
import 'package:provider/provider.dart';

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final UpdateRequiredViewModel vm = context.read<UpdateRequiredViewModel>();
    final (String? minimumVersion, bool canOpenStore) = context
        .select<UpdateRequiredViewModel, (String?, bool)>(
          (UpdateRequiredViewModel model) =>
              (model.minimumVersion, model.canOpenStore),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.updateRequiredTitle)),
      body: AdaptivePageBody(
        centerVertically: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                Icons.system_update,
                size: 64,
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.updateRequiredHeading,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              minimumVersion != null
                  ? l10n.updateRequiredBodyVersion(minimumVersion)
                  : l10n.updateRequiredBodyGeneric,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (canOpenStore) ...<Widget>[
              FilledButton.icon(
                onPressed: vm.openStore,
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.updateRequiredOpenStore),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: vm.tryAgain,
                child: Text(l10n.commonTryAgain),
              ),
            ] else
              FilledButton(
                onPressed: vm.tryAgain,
                child: Text(l10n.commonTryAgain),
              ),
          ],
        ),
      ),
    );
  }
}
