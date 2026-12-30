import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/credential_ui_state.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/credential_view_model.dart';
import 'package:provider/provider.dart';

part '../widgets/credential/absent_view.dart';
part '../widgets/credential/showing_view.dart';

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
    final CredentialViewModel vm = context.read<CredentialViewModel>();
    final CredentialUiState state = context
        .select<CredentialViewModel, CredentialUiState>(
          (CredentialViewModel model) => model.state,
        );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: vm.back),
        title: const Text('My credential'),
      ),
      body: switch (state) {
        CredentialLoading() => const AdaptivePageBody(
          centerVertically: true,
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Loading courier credential',
            ),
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
