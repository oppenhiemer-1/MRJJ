import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import 'phone.dart';

/// Waze link that starts navigation to the point.
Uri wazeUri(double lat, double lng) => Uri.parse('waze://?ll=$lat,$lng&navigate=yes');

/// Digits WhatsApp expects for a number: country code, no plus (9647XXXXXXXXX).
String whatsAppDigits(String phone) => (normalizePhone(phone) ?? phone).replaceAll(RegExp(r'\D'), '');

/// Driving directions. On the phone: Waze when it is installed (client request), otherwise the
/// phone's own maps app (Apple Maps on iPhone). On Windows: Google Maps in the browser.
Future<void> openDirections(double lat, double lng) async {
  if ((Platform.isIOS || Platform.isAndroid) && await _launch(wazeUri(lat, lng))) return;
  await _launch(Platform.isIOS
      ? Uri.parse('https://maps.apple.com/?daddr=$lat,$lng')
      : Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'));
}

/// Opens a WhatsApp chat with [phone]: the WhatsApp app when it is installed, otherwise wa.me
/// in the browser, which hands over to the app or WhatsApp Web. Returns false when nothing opened.
Future<bool> openWhatsApp(String phone) async {
  final digits = whatsAppDigits(phone);
  final app = Uri.parse('whatsapp://send?phone=$digits');
  if (await canLaunchUrl(app).catchError((_) => false) && await _launch(app)) return true;
  return _launch(Uri.parse('https://wa.me/$digits'));
}

/// launchUrl that reports a missing app as false instead of throwing.
Future<bool> _launch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
