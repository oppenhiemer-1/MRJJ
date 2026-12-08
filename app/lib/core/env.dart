/// Build-time configuration. Override with `--dart-define=API_BASE=https://api.example.com`.
abstract final class Env {
  static const String apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:8080');
  static const String apiPrefix = '/api/v1';

  /// OpenStreetMap tile template (plan 2: flutter_map with OSM tiles).
  static const String tileUrl = String.fromEnvironment('TILE_URL', defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
  static const String userAgentPackage = 'iq.mrj.admin';
}
