import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerSupportLauncher {
  const CustomerSupportLauncher();

  Future<bool> open(Uri uri) => launchUrl(
    uri,
    mode: uri.scheme == 'https'
        ? LaunchMode.externalApplication
        : LaunchMode.platformDefault,
  );
}

final customerSupportLauncherProvider = Provider<CustomerSupportLauncher>(
  (_) => const CustomerSupportLauncher(),
);
