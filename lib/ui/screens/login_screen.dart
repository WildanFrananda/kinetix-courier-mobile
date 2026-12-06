import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/viewmodels/login_view_model.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginViewModel vm = context.watch<LoginViewModel>();

    return Stack(
      children: <Widget>[
        Scaffold(
          appBar: AppBar(title: const Text('Driver Login')),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text('Kinetix Courier', textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (vm.awaitingCode) ...<Widget>[
                  const Text(
                    'Enter the six-digit code from your authenticator app.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey<String>('two-factor-code'),
                    keyboardType: TextInputType.number,
                    autocorrect: false,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      labelText: 'Authentication code',
                    ),
                    onChanged: vm.setCode,
                  ),
                ] else ...<Widget>[
                  TextField(
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(labelText: 'Email'),
                    onChanged: vm.setEmail,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    onChanged: vm.setPassword,
                  ),
                ],
                const SizedBox(height: 20),
                if (vm.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      vm.error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton(
                  onPressed: vm.submitting || vm.delayed
                      ? null
                      : vm.awaitingCode
                      ? vm.submitCode
                      : vm.submit,
                  child: vm.submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(),
                        )
                      : Text(vm.awaitingCode ? 'Verify' : 'Log in'),
                ),
                const SizedBox(height: 8),
                if (vm.awaitingCode)
                  TextButton(
                    onPressed: vm.submitting ? null : vm.cancelCode,
                    child: const Text('Sign in again'),
                  )
                else
                  TextButton(
                    onPressed: vm.navigateToRegister,
                    child: const Text("Don't have an account? Register"),
                  ),
              ],
            ),
          ),
        ),
        if (vm.awaitingBotChallenge && vm.botChallengeUri != null)
          TurnstileChallengeDialog(
            challengeUri: vm.botChallengeUri!,
            onToken: (String token) => vm.submit(turnstileToken: token),
            onCancel: vm.cancelBotChallenge,
            onError: vm.failBotChallenge,
          ),
      ],
    );
  }
}
