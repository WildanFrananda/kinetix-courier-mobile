import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/credential/credential_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/viewmodels/credential/credential_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/credential/absent_view.dart';
part '../../widgets/credential/showing_view.dart';

class CredentialScreen extends StatefulWidget {
  const CredentialScreen({super.key});

  @override
  State<CredentialScreen> createState() => _CredentialScreenState();
}

class _CredentialScreenState extends State<CredentialScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<CredentialViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final CredentialViewModel vm = context.read<CredentialViewModel>();
    final CredentialUiState state = context
        .select<CredentialViewModel, CredentialUiState>(
          (CredentialViewModel model) => model.state,
        );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: vm.back),
        title: Text(l10n.credentialTitle),
      ),
      body: switch (state) {
        CredentialLoading() => AdaptivePageBody(
          maxWidth: LayoutBreakpoints.contentMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.credentialLoadingSemantics,
                  ),
                ),
              ),
              const KinetixCardSkeleton(lines: 4),
            ],
          ),
        ),
        CredentialAbsent(:final bool requesting, :final Failure? error) =>
          _Absent(requesting: requesting, error: error, onRequest: vm.request),
        CredentialShowing(
          :final CourierCredential credential,
          :final bool requesting,
          :final Failure? error,
        ) =>
          _Showing(
            credential: credential,
            requesting: requesting,
            error: error,
            onRequest: vm.request,
            onShow: vm.showToVerifier,
          ),
      },
    );
  }
}
