import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

@lazySingleton
class StoreLauncher {
  Future<bool> openStoreUrl(String rawUrl) {
    final Uri? uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty) {
      return Future<bool>.value(false);
    }

    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
