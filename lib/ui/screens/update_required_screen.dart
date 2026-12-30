import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/update_required_view_model.dart';
import 'package:provider/provider.dart';

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UpdateRequiredViewModel vm = context.read<UpdateRequiredViewModel>();
    final (String? minimumVersion, bool canOpenStore) = context
        .select<UpdateRequiredViewModel, (String?, bool)>(
          (UpdateRequiredViewModel model) =>
              (model.minimumVersion, model.canOpenStore),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Update Required')),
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
                'Update the app',
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              minimumVersion != null
                  ? 'Kinetix Courier version $minimumVersion or newer is '
                        'required. Install the latest version from Google Play '
                        'or the App Store, then open it again.'
                  : 'Kinetix no longer accepts this version of Kinetix '
                        'Courier. Install the latest version from Google Play '
                        'or the App Store, then open it again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (canOpenStore) ...<Widget>[
              FilledButton.icon(
                onPressed: vm.openStore,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open store'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: vm.tryAgain,
                child: const Text('Try again'),
              ),
            ] else
              FilledButton(
                onPressed: vm.tryAgain,
                child: const Text('Try again'),
              ),
          ],
        ),
      ),
    );
  }
}
