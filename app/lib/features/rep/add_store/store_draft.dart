import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../data/local/rep_repository.dart';

/// One contact row of the add-store form.
class ContactDraft {
  ContactDraft({String name = '', String phone = '', this.roleCode, this.primary = false})
      : name = TextEditingController(text: name),
        phone = TextEditingController(text: phone);

  final TextEditingController name;
  final TextEditingController phone;
  String? roleCode;
  bool primary;

  void dispose() {
    name.dispose();
    phone.dispose();
  }

  Map<String, Object?> toJson() => {'name': name.text, 'phone': phone.text, 'role': roleCode, 'primary': primary};
  static ContactDraft fromJson(Map<String, dynamic> j) =>
      ContactDraft(name: '${j['name'] ?? ''}', phone: '${j['phone'] ?? ''}', roleCode: j['role'] as String?, primary: j['primary'] == true);
}

/// Everything the four steps collect; serialised to the local key-value table after every step
/// so a half-finished store survives the app being closed (plan 10.4).
class StoreDraft {
  StoreDraft();

  static const kvKey = 'draft.store';

  int step = 0;
  final name = TextEditingController();
  final address = TextEditingController();
  final notes = TextEditingController();
  String? territoryId;
  double? fixLat, fixLng, fixAccuracy;
  double? pinLat, pinLng;
  bool adjusted = false;
  NewPhoto? storefront;
  NewPhoto? interior;
  final contacts = <ContactDraft>[ContactDraft(primary: true)];
  bool? hasWarehouse;
  String? sizeCode;
  String? categoryCode;
  bool benchmark = false;
  int? rating;

  double? get lat => pinLat ?? fixLat;
  double? get lng => pinLng ?? fixLng;

  void dispose() {
    name.dispose();
    address.dispose();
    notes.dispose();
    for (final c in contacts) {
      c.dispose();
    }
  }

  static Map<String, Object?>? _photo(NewPhoto? p) => p == null
      ? null
      : {'kind': p.kind, 'path': p.path, 'taken_at': p.takenAt.toIso8601String(), 'lat': p.lat, 'lng': p.lng, 'bytes': p.bytes};

  static NewPhoto? _photoFrom(Object? o) {
    if (o is! Map) return null;
    return NewPhoto(
      kind: '${o['kind']}',
      path: '${o['path']}',
      takenAt: DateTime.parse('${o['taken_at']}'),
      lat: (o['lat'] as num?)?.toDouble(),
      lng: (o['lng'] as num?)?.toDouble(),
      bytes: (o['bytes'] as num?)?.toInt(),
    );
  }

  String encode() => jsonEncode({
        'step': step,
        'name': name.text,
        'address': address.text,
        'notes': notes.text,
        'territory_id': territoryId,
        'fix': [fixLat, fixLng, fixAccuracy],
        'pin': [pinLat, pinLng],
        'adjusted': adjusted,
        'storefront': _photo(storefront),
        'interior': _photo(interior),
        'contacts': [for (final c in contacts) c.toJson()],
        'has_warehouse': hasWarehouse,
        'size': sizeCode,
        'category': categoryCode,
        'benchmark': benchmark,
        'rating': rating,
      });

  static StoreDraft decode(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    double? d(Object? o) => (o as num?)?.toDouble();
    final fix = (j['fix'] as List?) ?? const [null, null, null];
    final pin = (j['pin'] as List?) ?? const [null, null];
    final contacts = [for (final c in (j['contacts'] as List? ?? const [])) ContactDraft.fromJson(Map<String, dynamic>.from(c as Map))];
    final draft = StoreDraft()
      ..step = (j['step'] as num?)?.toInt() ?? 0
      ..territoryId = j['territory_id'] as String?
      ..fixLat = d(fix[0])
      ..fixLng = d(fix[1])
      ..fixAccuracy = d(fix[2])
      ..pinLat = d(pin[0])
      ..pinLng = d(pin[1])
      ..adjusted = j['adjusted'] == true
      ..storefront = _photoFrom(j['storefront'])
      ..interior = _photoFrom(j['interior'])
      ..hasWarehouse = j['has_warehouse'] as bool?
      ..sizeCode = j['size'] as String?
      ..categoryCode = j['category'] as String?
      ..benchmark = j['benchmark'] == true
      ..rating = (j['rating'] as num?)?.toInt();
    draft.name.text = '${j['name'] ?? ''}';
    draft.address.text = '${j['address'] ?? ''}';
    draft.notes.text = '${j['notes'] ?? ''}';
    if (contacts.isNotEmpty) {
      for (final c in draft.contacts) {
        c.dispose();
      }
      draft.contacts
        ..clear()
        ..addAll(contacts);
    }
    return draft;
  }
}
