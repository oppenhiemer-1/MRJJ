/// Build-time configuration. Override with `--dart-define=API_BASE=https://api.example.com`.
abstract final class Env {
  static const String apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:8080');
  static const String apiPrefix = '/api/v1';

  /// Cleans a server address typed on the phone: adds https:// when no scheme is given and drops a
  /// trailing slash or /api/v1. Returns null when it is not an http(s) address with a host.
  static String? normalizeServer(String input) {
    var s = input.trim();
    if (s.isEmpty) return null;
    if (!s.contains('://')) s = 'https://$s';
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith(apiPrefix)) s = s.substring(0, s.length - apiPrefix.length);
    final u = Uri.tryParse(s);
    if (u == null || !(u.scheme == 'https' || u.scheme == 'http') || u.host.isEmpty || u.hasQuery || u.hasFragment) return null;
    return s;
  }

  /// OpenStreetMap tile template (plan 2: flutter_map with OSM tiles).
  static const String tileUrl = String.fromEnvironment('TILE_URL', defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
  static const String userAgentPackage = 'iq.mrj.admin';
}
