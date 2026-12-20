import 'package:url_launcher/url_launcher.dart';

/// Opens things outside the app. Both return false when nothing can handle
/// the link (e.g. a device with no phone app).
abstract final class ExternalLauncher {
  /// Opens the phone app with [phone] ready to call. Kuwait's `+965` is added
  /// unless the number already carries a country code.
  static Future<bool> call(String phone) {
    var number = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (number.startsWith('00')) number = '+${number.substring(2)}';
    if (!number.startsWith('+')) {
      number = number.startsWith('965') && number.length > 8
          ? '+$number'
          : '+965$number';
    }
    return _open(Uri(scheme: 'tel', path: number));
  }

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
