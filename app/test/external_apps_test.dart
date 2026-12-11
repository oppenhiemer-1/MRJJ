import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/core/external_apps.dart';

void main() {
  test('WhatsApp gets the international digits without the plus', () {
    expect(whatsAppDigits('+9647701234567'), '9647701234567');
    expect(whatsAppDigits('0770 123 4567'), '9647701234567');
    expect(whatsAppDigits('٠٧٧٠١٢٣٤٥٦٧'), '9647701234567');
  });

  test('Waze link starts navigation to the store', () {
    expect(wazeUri(33.3152, 44.3661).toString(), 'waze://?ll=33.3152,44.3661&navigate=yes');
  });
}
