import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/env.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/admin_api.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../widgets/map_pins.dart';
import '../rep/widgets/rep_ui.dart';
import 'manager_providers.dart';
import 'manager_routes.dart';
import 'widgets/manager_ui.dart';

/// Baghdad, where the map starts until the team's positions arrive.
const _home = LatLng(33.3152, 44.3661);
const _homeZoom = 11.0;

/// Manager Map tab (plan 11): every visible store, clustered by the server for the viewport,
/// plus live rep positions refreshed every [livePoll]. Reps without a point for too long during
/// an open shift show as "signal lost" (server setting signal_lost_minutes).
class ManagerMapScreen extends ConsumerStatefulWidget {
  const ManagerMapScreen({super.key, this.focusRepId});

  final String? focusRepId;

  @override
  ConsumerState<ManagerMapScreen> createState() => _ManagerMapScreenState();
}

class _ManagerMapScreenState extends ConsumerState<ManagerMapScreen> {
  final _map = MapController();
  bool _ready = false;
  bool _moved = false;
  bool _placed = false;
  bool _showStores = true;
  bool _showReps = true;
  List<MapPoint> _points = const [];
  Object? _pointsError;
  MapPoint? _store;
  String? _repId;
  Timer? _debounce;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _repId = widget.focusRepId;
  }

  @override
  void didUpdateWidget(ManagerMapScreen old) {
    super.didUpdateWidget(old);
    if (old.focusRepId != widget.focusRepId && widget.focusRepId != null) {
      _repId = widget.focusRepId;
      _store = null;
      _placed = false;
      _moved = false;
      _place(ref.read(liveRepsProvider).value?.reps);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadPoints() async {
    if (!_ready || !_showStores) return;
    final gen = ++_gen;
    final cam = _map.camera;
    final b = cam.visibleBounds;
    try {
      final pts = await ref.read(adminApiProvider).mapPoints(const StoreFilter(), [b.west, b.south, b.east, b.north], cam.zoom.round());
      if (mounted && gen == _gen) {
        setState(() {
          _points = pts;
          _pointsError = null;
        });
      }
    } catch (e) {
      // Keep the pins already on the map and say we are offline.
      if (mounted && gen == _gen) setState(() => _pointsError = e);
    }
  }

  /// First camera: the focused rep, else the whole team's positions, unless the user already moved.
  void _place(List<LiveRep>? reps) {
    if (_placed || !_ready || _moved || reps == null) return;
    _placed = true;
    final focus = reps.where((r) => r.repId == widget.focusRepId && r.lat != null).firstOrNull;
    if (focus != null) {
      _map.move(LatLng(focus.lat!, focus.lng!), 14);
      return;
    }
    _fitTeam(reps);
  }

  void _fitTeam(List<LiveRep> reps) {
    final pts = [for (final r in reps) if (r.lat != null) LatLng(r.lat!, r.lng!)];
    if (pts.isEmpty) {
      _map.move(_home, _homeZoom);
    } else if (pts.length == 1) {
      _map.move(pts.first, 13);
    } else {
      _map.fitCamera(CameraFit.bounds(bounds: LatLngBounds.fromPoints(pts), padding: const EdgeInsets.fromLTRB(48, 160, 48, 160), maxZoom: 14));
    }
  }

  void _zoom(double by) => _map.move(_map.camera.center, (_map.camera.zoom + by).clamp(4, 18));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final live = ref.watch(liveRepsProvider);
    final reps = live.value?.reps ?? const <LiveRep>[];
    ref.listen(liveRepsProvider, (_, next) => _place(next.value?.reps));
    final lost = reps.where((r) => r.signalLost).length;
    final active = reps.where((r) => r.onShift && !r.signalLost).length;
    final rep = reps.where((r) => r.repId == _repId).firstOrNull;
    final store = _store;
    final error = live.error ?? _pointsError;

    return Stack(children: [
      FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: _home,
          initialZoom: _homeZoom,
          minZoom: 4,
          maxZoom: 18,
          backgroundColor: BrandTokens.mapCanvas,
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          onMapReady: () {
            _ready = true;
            _loadPoints();
            _place(ref.read(liveRepsProvider).value?.reps);
          },
          onTap: (_, _) => setState(() {
            _store = null;
            _repId = null;
          }),
          onPositionChanged: (_, hasGesture) {
            if (hasGesture) _moved = true;
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 350), _loadPoints);
          },
        ),
        children: [
          TileLayer(urlTemplate: Env.tileUrl, userAgentPackageName: Env.userAgentPackage, tileBuilder: darkModeTileBuilder),
          if (_showStores)
            MarkerLayer(markers: [
              for (final p in _points)
                if (p.isCluster)
                  Marker(
                    point: LatLng(p.lat, p.lng),
                    width: ClusterBubble.sizeFor(p.count),
                    height: ClusterBubble.sizeFor(p.count),
                    child: GestureDetector(
                      onTap: () => _map.move(LatLng(p.lat, p.lng), (_map.camera.zoom + 2).clamp(4, 18)),
                      child: ClusterBubble(count: p.count, label: context.n(p.count)),
                    ),
                  )
                else
                  Marker(
                    point: LatLng(p.lat, p.lng),
                    width: StorePin.size.width,
                    height: StorePin.size.height,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _store = p;
                        _repId = null;
                      }),
                      child: StorePin(sizeCode: p.sizeCode, benchmark: p.isBenchmark, selected: store?.id == p.id),
                    ),
                  ),
            ]),
          if (_showReps)
            MarkerLayer(markers: [
              for (final r in reps)
                if (r.lat != null)
                  Marker(
                    point: LatLng(r.lat!, r.lng!),
                    width: RepMarker.size,
                    height: RepMarker.size,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _repId = r.repId;
                        _store = null;
                      }),
                      child: Semantics(
                        label: r.fullName,
                        child: RepMarker(lost: r.signalLost, offShift: !r.onShift, selected: r.repId == _repId),
                      ),
                    ),
                  ),
            ]),
        ],
      ),
      PositionedDirectional(
        top: RepTokens.sm,
        start: RepTokens.margin,
        end: RepTokens.margin,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(RepTokens.md),
            decoration: repBox(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(l.mgrTabMap, style: RepText.headline())),
                if (live.hasValue) Text(l.repsActiveOffline(context.n(active), context.n(lost)), style: RepText.labelSm(BrandTokens.success)),
              ]),
              const SizedBox(height: RepTokens.sm),
              Row(children: [
                RepChip(label: l.layerStores, selected: _showStores, onTap: () {
                  setState(() => _showStores = !_showStores);
                  _loadPoints();
                }),
                const SizedBox(width: RepTokens.sm),
                RepChip(label: l.layerReps, selected: _showReps, onTap: () => setState(() => _showReps = !_showReps)),
              ]),
            ]),
          ),
          if (error != null) ...[const SizedBox(height: RepTokens.sm), ManagerStaleBanner(error: error)],
        ]),
      ),
      PositionedDirectional(
        end: RepTokens.margin,
        top: 170,
        child: Column(children: [
          RepIconButton(icon: Icons.add, tooltip: l.zoomIn, onPressed: () => _zoom(1)),
          const SizedBox(height: RepTokens.sm),
          RepIconButton(icon: Icons.remove, tooltip: l.zoomOut, onPressed: () => _zoom(-1)),
          const SizedBox(height: RepTokens.sm),
          RepIconButton(icon: Icons.my_location, tooltip: l.recenter, iconColor: BrandTokens.yellow, onPressed: () => _fitTeam(reps)),
        ]),
      ),
      PositionedDirectional(
        start: RepTokens.margin,
        end: RepTokens.margin,
        bottom: RepTokens.lg,
        child: store != null
            ? _StoreSheet(point: store)
            : rep != null
                ? _RepSheet(rep: rep)
                : const _Legend(),
      ),
    ]);
  }
}

class _StoreSheet extends ConsumerWidget {
  const _StoreSheet({required this.point});

  final MapPoint point;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final status = point.status ?? 'pending';
    return Container(
      padding: const EdgeInsets.all(RepTokens.lg),
      decoration: repBox(shadow: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(point.name ?? '', style: RepText.titleLg())),
          RepPill(label: context.statusLabel(status), color: RepPill.forStatus(status)),
        ]),
        const SizedBox(height: RepTokens.sm),
        Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.xs, children: [
          if (point.sizeCode != null)
            RepPill(label: lookups.label('store_size', point.sizeCode!, context.isAr), color: BrandTokens.ink3, textColor: BrandTokens.white, thinBorder: true),
          if (point.isBenchmark) RepPill(label: l.repBenchmark, color: BrandTokens.yellow),
        ]),
        const SizedBox(height: RepTokens.md),
        RepButton(label: l.repOpenStore, onPressed: point.id == null ? null : () => context.push(ManagerRoutes.store(point.id!))),
      ]),
    );
  }
}

class _RepSheet extends StatelessWidget {
  const _RepSheet({required this.rep});

  final LiveRep rep;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (label, color) = repStatus(context, signalLost: rep.signalLost, onShift: rep.onShift);
    final seen = rep.recordedAt == null ? l.neverSeen : l.lastSeenAgo(context.ago(rep.recordedAt));
    return Container(
      padding: const EdgeInsets.all(RepTokens.lg),
      decoration: repBox(shadow: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(rep.fullName, style: RepText.titleLg())),
          RepPill(label: label, color: color, textColor: color == BrandTokens.ink3 ? BrandTokens.white : BrandTokens.line),
        ]),
        const SizedBox(height: RepTokens.xs),
        Text(
          [if (rep.territoryName != null) rep.territoryName!, seen, if (rep.battery != null) l.batteryPct(context.n(rep.battery!))].join(' • '),
          style: RepText.body(rep.signalLost ? BrandTokens.danger : BrandTokens.mute),
        ),
        const SizedBox(height: RepTokens.sm),
        Text(l.todayCounts(context.n(rep.visitsToday), context.n(rep.storesToday)), style: RepText.label(BrandTokens.yellow)),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget dot(String label, Color c) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: BrandTokens.line))),
          const SizedBox(width: RepTokens.xs),
          Text(label, style: RepText.labelSm()),
        ]);
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: RepTokens.md, vertical: RepTokens.sm),
        decoration: repBox(radius: RepTokens.radiusControl),
        child: Wrap(spacing: RepTokens.md, runSpacing: RepTokens.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
          dot(l.legendLarge, sizeColor('large')),
          dot(l.legendMedium, sizeColor('medium')),
          dot(l.legendSmall, sizeColor('small')),
          dot(l.onShift, BrandTokens.success),
          dot(l.signalLost, BrandTokens.danger),
        ]),
      ),
    );
  }
}
