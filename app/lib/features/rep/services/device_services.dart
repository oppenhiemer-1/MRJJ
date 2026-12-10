import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../data/local/rep_repository.dart';

/// One GPS fix.
class Fix {
  const Fix(this.lat, this.lng, this.accuracyM, {this.mocked = false, this.speedMps, this.at});
  Fix.of(Position p) : this(p.latitude, p.longitude, p.accuracy, mocked: p.isMocked, speedMps: p.speed, at: p.timestamp);
  final double lat;
  final double lng;
  final double accuracyM;
  final bool mocked;
  final double? speedMps;

  /// When the fix was taken (tracking); null for one-off fixes.
  final DateTime? at;
}

enum LocationProblem { servicesOff, denied, deniedForever }

class LocationException implements Exception {
  const LocationException(this.problem);
  final LocationProblem problem;
}

/// Fresh high-accuracy fixes for store creation and check-in (plan section 9, last bullet).
class LocationService {
  Future<void> _ensure() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationException(LocationProblem.servicesOff);
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) throw const LocationException(LocationProblem.deniedForever);
    if (p == LocationPermission.denied) throw const LocationException(LocationProblem.denied);
  }

  Future<Fix> current() async {
    await _ensure();
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, timeLimit: Duration(seconds: 20)),
    );
    return Fix(p.latitude, p.longitude, p.accuracy, mocked: p.isMocked);
  }

  /// Live fixes while the add-store map is open.
  Stream<Fix> watch() async* {
    await _ensure();
    yield* Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best))
        .map((p) => Fix(p.latitude, p.longitude, p.accuracy, mocked: p.isMocked));
  }

  Future<void> openSettings() => Geolocator.openAppSettings();
}

/// Great-circle distance in metres (same formula as the server's distanceM).
double distanceM(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371008.8;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final h = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(h));
}

/// Camera capture compressed to 1600px long edge, JPEG 75 (plan section 8, "Photos").
class PhotoService {
  final _picker = ImagePicker();

  /// Camera only on the phone. The Windows preview build has no camera API, so it picks a file instead.
  Future<NewPhoto?> capture(String kind, Fix? at) async {
    final shot = await _picker.pickImage(
      source: Platform.isIOS || Platform.isAndroid ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 75,
    );
    if (shot == null) return null;
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}${Platform.pathSeparator}mrj_photos');
    await dir.create(recursive: true);
    final dest = '${dir.path}${Platform.pathSeparator}${newId()}.jpg';
    if (Platform.isIOS || Platform.isAndroid) {
      final out = await FlutterImageCompress.compressAndGetFile(shot.path, dest, minWidth: 1600, minHeight: 1600, quality: 75);
      if (out == null) await File(shot.path).copy(dest);
    } else {
      await File(shot.path).copy(dest);
    }
    final bytes = await File(dest).length();
    return NewPhoto(kind: kind, path: dest, takenAt: DateTime.now().toUtc(), lat: at?.lat, lng: at?.lng, bytes: bytes);
  }
}
