import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/widgets/auth/turnstile_challenge_dialog.dart';
import 'package:kinetix_courier/viewmodels/register_view_model.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterViewModel vm = context.watch<RegisterViewModel>();

    return Stack(
      children: <Widget>[
        Scaffold(
          appBar: AppBar(title: const Text('Register Driver')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'Driver Account Registration',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  onChanged: vm.setName,
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email'),
                  onChanged: vm.setEmail,
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    helperText: '8 to 15 digits, optionally after a +',
                  ),
                  onChanged: vm.setPhone,
                ),
                const SizedBox(height: 12),
                TextField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    helperText: '12 characters or more, at most 72 bytes',
                  ),
                  onChanged: vm.setPassword,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Plate (e.g. B 1234 XYZ)',
                  ),
                  onChanged: vm.setVehiclePlate,
                ),
                const SizedBox(height: 12),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Capacity (kg)',
                    helperText: '1 to 5000',
                  ),
                  onChanged: vm.setCapacityKg,
                ),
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
                if (vm.successMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      vm.successMessage!,
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                FilledButton(
                  onPressed: vm.submitting || vm.delayed ? null : vm.submit,
                  child: vm.submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(),
                        )
                      : const Text('Submit Registration'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: vm.backToLogin,
                  child: const Text('Back to Login'),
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
