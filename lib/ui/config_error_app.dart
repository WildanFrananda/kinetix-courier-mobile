import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';

class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.problems, super.key});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kinetix Courier',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        appBar: AppBar(title: const Text('This build cannot start')),
        body: AdaptivePageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  'The app was built without settings it needs to reach the '
                  'Kinetix edge and prove it is genuine, so it does not start.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 16),
              for (final String problem in problems)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: StatusBanner(message: problem, liveRegion: false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
