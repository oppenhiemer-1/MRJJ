import 'dart:math' as math;

import '../services/device_services.dart';

/// Which GPS fixes become track points (plan section 9): one every [stepM] of movement or every
/// [interval] while moving, whichever comes first; one every [heartbeat] when standing still; fixes
/// less accurate than [maxAccuracyM] are dropped. Values come from server settings.
class TrackSampler {
  TrackSampler({required this.stepM, required this.interval, required this.heartbeat, required this.maxAccuracyM});

  final double stepM;
  final Duration interval;
  final Duration heartbeat;
  final double maxAccuracyM;

  Fix? _last;
  DateTime? _lastAt;

  /// True when [fix], taken at [at], should be stored.
  bool take(Fix fix, DateTime at) {
    if (fix.accuracyM > maxAccuracyM) return false;
    final last = _last, lastAt = _lastAt;
    if (last == null || lastAt == null || at.isBefore(lastAt)) return _keep(fix, at);
    final moved = distanceM(last.lat, last.lng, fix.lat, fix.lng);
    final elapsed = at.difference(lastAt);
    // Movement smaller than the fixes' own uncertainty is GPS jitter, not walking.
    final moving = moved >= math.max(fix.accuracyM, last.accuracyM);
    if (moved >= stepM || (moving && elapsed >= interval) || elapsed >= heartbeat) return _keep(fix, at);
    return false;
  }

  bool _keep(Fix fix, DateTime at) {
    _last = fix;
    _lastAt = at;
    return true;
  }
}
