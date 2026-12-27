import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

Future<bool> openExternalUrl(Uri uri) async {
  final mode = kIsWeb
      ? LaunchMode.platformDefault
      : LaunchMode.externalApplication;
  try {
    return await launchUrl(uri, mode: mode);
  } catch (_) {
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }
}
