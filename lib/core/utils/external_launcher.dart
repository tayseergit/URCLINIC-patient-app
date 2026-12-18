import 'package:url_launcher/url_launcher.dart';

/// Opens things outside the app. Both return false when nothing can handle
/// the link (e.g. a device with no phone app).
abstract final class ExternalLauncher {
  /// Opens the phone app with [phone] ready to call.
  static Future<bool> call(String phone) =>
      _open(Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), '')));

  /// Opens a Google Maps link in the maps app or the browser.
  static Future<bool> maps(String url) => _open(Uri.parse(url));

  static Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
