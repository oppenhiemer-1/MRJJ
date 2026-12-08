import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/env.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/router.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/admin_api.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/map_pins.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import '../stores/store_detail_panel.dart';

/// Baghdad, where most of the field team works; the map recentres here.
const _home = LatLng(33.3152, 44.3661);
const _homeZoom = 12.0;
const _livePoll = Duration(seconds: 15);

/// Figma Live map frame: map card (stores, live reps, today's route, filters, zoom, key) and
/// the 326-wide rep list with the selected rep's route summary.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.focusRepId});

  final String? focusRepId;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();
  bool _ready = false;
  bool _showStores = true;
  bool _showReps = true;
  bool _showRoute = true;
  List<MapPoint> _points = const [];
  List<LiveRep> _reps = const [];
  DateTime? _liveAt;
  Object? _liveError;
  String? _selectedRep;
  bool _focusDone = false;
  DateTime _trackDay = DateTime.now();
  Track? _track;
  bool _trackLoading = false;
  String _q = '';
  Timer? _poll;
  Timer? _tick;
  Timer? _moveDebounce;
  int _pointsGen = 0;

  @override
  void initState() {
    super.initState();
    _selectedRep = widget.focusRepId;
    _loadLive();
    _poll = Timer.periodic(_livePoll, (_) => _loadLive());
    // Keeps the "updated n ago" labels fresh between polls.
    _tick = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
    if (_selectedRep != null) _loadTrack();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _tick?.cancel();
    _moveDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadLive() async {
    try {
      final r = await ref.read(adminApiProvider).liveReps();
      if (!mounted) return;
      setState(() {
        _reps = r.reps;
        _liveAt = DateTime.now();
        _liveError = null;
      });
      _maybeFocus();
    } catch (e) {
      if (mounted) setState(() => _liveError = e);
    }
  }

  void _maybeFocus() {
    if (_focusDone || !_ready || widget.focusRepId == null) return;
    final rep = _reps.where((r) => r.repId == widget.focusRepId && r.lat != null).firstOrNull;
    if (rep == null) return;
    _focusDone = true;
    _map.move(LatLng(rep.lat!, rep.lng!), 14);
  }

  Future<void> _loadPoints() async {
    if (!_ready || !_showStores) return;
    final gen = ++_pointsGen;
    final cam = _map.camera;
    final b = cam.visibleBounds;
    try {
      final pts = await ref.read(adminApiProvider).mapPoints(const StoreFilter(), [b.west, b.south, b.east, b.north], cam.zoom.round());
      if (mounted && gen == _pointsGen) setState(() => _points = pts);
    } catch (_) {
      // Keep the previous pins; the live status line reports connectivity.
    }
  }

  Future<void> _loadTrack() async {
    final id = _selectedRep;
    if (id == null) return;
    setState(() => _trackLoading = true);
    try {
      final t = await ref.read(adminApiProvider).track(id, _trackDay);
      if (mounted && id == _selectedRep) setState(() => _track = t);
    } catch (_) {
      if (mounted) setState(() => _track = null);
    } finally {
      if (mounted) setState(() => _trackLoading = false);
    }
  }

  void _selectRep(LiveRep r) {
    setState(() {
      _selectedRep = r.repId;
      _track = null;
      _trackDay = DateTime.now();
    });
    if (r.lat != null) _map.move(LatLng(r.lat!, r.lng!), _map.camera.zoom < 13 ? 14 : _map.camera.zoom);
    _loadTrack();
  }

  void _zoom(double by) => _map.move(_map.camera.center, (_map.camera.zoom + by).clamp(3, 18));

  Future<void> _openStore(String id) => showDialog<void>(
        context: context,
        barrierColor: BrandTokens.scrim,
        builder: (c) => Center(
          child: SizedBox(
            width: 360,
            height: 640,
            child: Material(
              color: Colors.transparent,
              child: StoreDetailPanel(storeId: id, onClose: () => Navigator.pop(c), onChanged: _loadPoints),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lost = _reps.where((r) => r.signalLost).length;
    final active = _reps.where((r) => r.onShift && !r.signalLost).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(title: l.navMap, subtitle: l.mapSubtitle, actions: [
          if (_liveError != null)
            DotLabel(label: l.systemsDown, color: BrandTokens.danger, style: BrandText.cellStrong(BrandTokens.danger))
          else if (_liveAt != null)
            DotLabel(label: l.mapLastUpdate(context.ago(_liveAt)), color: BrandTokens.success, style: BrandText.cellStrong(BrandTokens.success)),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Figma 3:765: rep list on the start side, map filling the rest.
            SizedBox(width: 326, child: _repList(context, active, lost)),
            const SizedBox(width: BrandTokens.s16),
            Expanded(child: _mapCard(context)),
          ]),
        ),
      ]),
    );
  }

  Widget _mapCard(BuildContext context) {
    final l = context.l;
    final track = _showRoute ? _track : null;
    final selected = _reps.where((r) => r.repId == _selectedRep).firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(BrandTokens.radiusCard),
      child: ColoredBox(
        color: BrandTokens.mapCanvas,
        child: Stack(children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _home,
              initialZoom: _homeZoom,
              minZoom: 3,
              maxZoom: 18,
              backgroundColor: BrandTokens.mapCanvas,
              onMapReady: () {
                _ready = true;
                _loadPoints();
                _maybeFocus();
              },
              onPositionChanged: (_, _) {
                _moveDebounce?.cancel();
                _moveDebounce = Timer(const Duration(milliseconds: 350), _loadPoints);
              },
            ),
            children: [
              TileLayer(urlTemplate: Env.tileUrl, userAgentPackageName: Env.userAgentPackage, tileBuilder: darkModeTileBuilder),
              if (track != null && track.points.length > 1)
                PolylineLayer(polylines: [
                  Polyline(
                    points: [for (final p in track.points) LatLng(p.lat, p.lng)],
                    color: BrandTokens.yellow,
                    strokeWidth: 4,
                    borderColor: BrandTokens.inkDeep,
                    borderStrokeWidth: 3,
                  ),
                ]),
              if (_showStores)
                MarkerLayer(markers: [
                  for (final p in _points)
                    if (p.isCluster)
                      Marker(
                        point: LatLng(p.lat, p.lng),
                        width: ClusterBubble.sizeFor(p.count),
                        height: ClusterBubble.sizeFor(p.count),
                        child: GestureDetector(
                          onTap: () => _map.move(LatLng(p.lat, p.lng), (_map.camera.zoom + 2).clamp(3, 18)),
                          child: ClusterBubble(count: p.count, label: context.n(p.count)),
                        ),
                      )
                    else
                      Marker(
                        point: LatLng(p.lat, p.lng),
                        width: StorePin.size.width,
                        height: StorePin.size.height,
                        alignment: Alignment.topCenter,
                        child: Tooltip(
                          message: p.name ?? '',
                          child: GestureDetector(
                            onTap: p.id == null ? null : () => _openStore(p.id!),
                            child: StorePin(sizeCode: p.sizeCode, benchmark: p.isBenchmark),
                          ),
                        ),
                      ),
                ]),
              if (track != null)
                MarkerLayer(markers: [
                  for (var i = 0; i < track.visits.length; i++)
                    if (track.visits[i].lat != null)
                      Marker(
                        point: LatLng(track.visits[i].lat!, track.visits[i].lng!),
                        width: 25,
                        height: 25,
                        child: Tooltip(
                          message: '${track.visits[i].storeName ?? ''} · ${context.duration(track.visits[i].duration)}',
                          child: VisitStop(number: i + 1),
                        ),
                      ),
                ]),
              if (_showReps)
                MarkerLayer(markers: [
                  for (final r in _reps)
                    if (r.lat != null)
                      Marker(
                        point: LatLng(r.lat!, r.lng!),
                        width: RepMarker.size,
                        height: RepMarker.size,
                        child: Tooltip(
                          message: r.fullName,
                          child: GestureDetector(
                            onTap: () => _selectRep(r),
                            child: RepMarker(lost: r.signalLost, offShift: !r.onShift, selected: r.repId == _selectedRep),
                          ),
                        ),
                      ),
                ]),
              if (_showReps && selected != null && selected.lat != null)
                MarkerLayer(markers: [
                  Marker(
                    point: LatLng(selected.lat!, selected.lng!),
                    width: 180,
                    height: 66,
                    alignment: const Alignment(-1.35, 0),
                    child: _Callout(rep: selected),
                  ),
                ]),
            ],
          ),
          // Layer toggles (Figma "map filters", 478×40, top centre).
          Positioned(
            top: 18,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16),
                decoration: BoxDecoration(color: BrandTokens.ink2, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _Toggle(label: l.layerReps, on: _showReps, onTap: () => setState(() => _showReps = !_showReps)),
                  const _Sep(),
                  _Toggle(
                    label: l.layerStores,
                    on: _showStores,
                    onTap: () {
                      setState(() => _showStores = !_showStores);
                      _loadPoints();
                    },
                  ),
                  const _Sep(),
                  _Toggle(label: l.layerRoute, on: _showRoute, onTap: () => setState(() => _showRoute = !_showRoute), check: true),
                ]),
              ),
            ),
          ),
          // Zoom / recenter (Figma 38×122, top-left).
          Positioned(
            top: 20,
            left: 18,
            child: Container(
              width: 38,
              padding: const EdgeInsets.symmetric(vertical: BrandTokens.s4),
              decoration: BoxDecoration(color: BrandTokens.ink2, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
              child: Column(children: [
                _MapButton(icon: Icons.add, tooltip: l.zoomIn, onTap: () => _zoom(1)),
                _MapButton(icon: Icons.remove, tooltip: l.zoomOut, onTap: () => _zoom(-1)),
                _MapButton(icon: Icons.my_location, tooltip: l.recenter, onTap: () => _map.move(_home, _homeZoom)),
              ]),
            ),
          ),
          // Key (Figma 450×38, bottom centre).
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16),
                decoration: BoxDecoration(color: BrandTokens.ink2, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  DotLabel(label: l.legendLarge, color: sizeColor('large')),
                  const SizedBox(width: BrandTokens.s12),
                  DotLabel(label: l.legendMedium, color: sizeColor('medium')),
                  const SizedBox(width: BrandTokens.s12),
                  DotLabel(label: l.legendSmall, color: sizeColor('small')),
                  const SizedBox(width: BrandTokens.s12),
                  Container(width: 18, height: 3, color: BrandTokens.yellow),
                  const SizedBox(width: BrandTokens.s6),
                  Text(l.legendRoute, style: BrandText.caption(BrandTokens.yellow)),
                ]),
              ),
            ),
          ),
          Positioned(left: 18, bottom: 22, child: Text(l.mapAttribution, style: BrandText.micro())),
        ]),
      ),
    );
  }

  Widget _repList(BuildContext context, int active, int lost) {
    final l = context.l;
    final q = _q.trim().toLowerCase();
    final reps = [..._reps.where((r) => q.isEmpty || r.fullName.toLowerCase().contains(q))]
      ..sort((a, b) {
        int rank(LiveRep r) => r.signalLost ? 1 : (r.onShift ? 0 : 2);
        final c = rank(a).compareTo(rank(b));
        return c != 0 ? c : a.fullName.compareTo(b.fullName);
      });
    final sel = _reps.where((r) => r.repId == _selectedRep).firstOrNull;
    return BrandCard(
      padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s16, vertical: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.repsInField, style: BrandText.panelTitle().copyWith(fontSize: 18)),
        Text(l.repsActiveOffline(context.n(active), context.n(lost)), style: BrandText.cell(BrandTokens.success)),
        const SizedBox(height: BrandTokens.s8),
        SearchInput(hint: l.repSearchHint, onChanged: (v) => setState(() => _q = v)),
        const SizedBox(height: BrandTokens.s8),
        Expanded(
          child: _reps.isEmpty && _liveAt == null
              ? (_liveError != null ? ErrorView(error: _liveError!, onRetry: _loadLive) : const LoadingView())
              : reps.isEmpty
                  ? EmptyView(text: l.noResults)
                  : ListView.separated(
                      itemCount: reps.length,
                      separatorBuilder: (_, _) => const SizedBox(height: BrandTokens.s4),
                      itemBuilder: (context, i) => _RepRow(
                        rep: reps[i],
                        selected: reps[i].repId == _selectedRep,
                        onTap: () => _selectRep(reps[i]),
                      ),
                    ),
        ),
        if (sel != null) ...[
          const SizedBox(height: BrandTokens.s8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12, vertical: BrandTokens.s10),
            decoration: BoxDecoration(color: BrandTokens.ink, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l.routeOf(sel.fullName), style: BrandText.bodyStrong(), overflow: TextOverflow.ellipsis)),
                SizedBox(
                  width: 128,
                  height: 30,
                  child: DateField(
                    value: _trackDay,
                    allowClear: false,
                    format: context.dateShort,
                    onChanged: (d) {
                      if (d == null) return;
                      setState(() => _trackDay = d);
                      _loadTrack();
                    },
                  ),
                ),
              ]),
              const SizedBox(height: BrandTokens.s4),
              if (_trackLoading)
                const SizedBox(height: 32, child: LoadingView())
              else if (_track == null || _track!.points.isEmpty)
                Text(l.noTrack, style: BrandText.cell(BrandTokens.mute))
              else ...[
                Text(
                  l.completedVisitsKm(
                    context.n(_track!.visits.where((v) => v.checkOutAt != null).length),
                    context.n(_track!.distanceM / 1000, decimals: 1),
                  ),
                  style: BrandText.cell(BrandTokens.yellow),
                ),
                if (_track!.shifts.isNotEmpty && _track!.shifts.first.start != null)
                  Text(l.shiftStartedAt(context.time(_track!.shifts.first.start!)), style: BrandText.micro()),
              ],
            ]),
          ),
        ],
      ]),
    );
  }
}

class _RepRow extends StatelessWidget {
  const _RepRow({required this.rep, required this.selected, required this.onTap});

  final LiveRep rep;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final (String status, Color color) = rep.signalLost
        ? (l.signalLost, BrandTokens.danger)
        : rep.recordedAt == null
            ? (l.neverSeen, BrandTokens.mute)
            : (context.ago(rep.recordedAt), rep.onShift ? BrandTokens.success : BrandTokens.mute);
    return Material(
      color: selected ? BrandTokens.ink3 : Colors.transparent,
      borderRadius: BorderRadius.circular(BrandTokens.radiusField),
      child: InkWell(
        borderRadius: BorderRadius.circular(BrandTokens.radiusField),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(BrandTokens.s12, BrandTokens.s8, BrandTokens.s12, BrandTokens.s8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(rep.fullName, style: BrandText.bodyStrong().copyWith(fontSize: 14), overflow: TextOverflow.ellipsis)),
              DotLabel(label: status, color: color, style: BrandText.micro(color)),
            ]),
            Text(l.repLineVisits(rep.territoryName ?? l.none, context.n(rep.visitsToday)), style: BrandText.caption()),
            if (selected)
              InkWell(
                onTap: () => context.go(Routes.rep(rep.repId)),
                child: Text(l.viewProfile, style: BrandText.micro(BrandTokens.yellow)),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.rep});

  final LiveRep rep;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12, vertical: 7),
      decoration: BoxDecoration(color: BrandTokens.ink2, borderRadius: BorderRadius.circular(BrandTokens.radiusField)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        DotLabel(label: rep.fullName, color: BrandTokens.white, style: BrandText.bodyStrong()),
        Text(
          rep.signalLost
              ? l.signalLost
              : '${rep.recordedAt == null ? l.neverSeen : l.lastSeenAgo(context.ago(rep.recordedAt))}'
                  '${rep.battery == null ? '' : ' · ${l.batteryPct(context.n(rep.battery!))}'}',
          style: BrandText.micro(rep.signalLost ? BrandTokens.danger : BrandTokens.success),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ]),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.on, required this.onTap, this.check = false});

  final String label;
  final bool on;
  final VoidCallback onTap;
  final bool check;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s4, vertical: BrandTokens.s8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (check)
              Icon(on ? Icons.check_box : Icons.check_box_outline_blank, size: 14, color: on ? BrandTokens.white : BrandTokens.mute)
            else
              Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? BrandTokens.white : BrandTokens.ink3)),
            const SizedBox(width: BrandTokens.s6),
            Text(label, style: BrandText.cellStrong(on ? BrandTokens.white : BrandTokens.mute)),
          ]),
        ),
      );
}

class _Sep extends StatelessWidget {
  const _Sep();

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s12), child: Text('|', style: BrandText.cellStrong()));
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: InkWell(onTap: onTap, child: SizedBox(height: 36, child: Center(child: Icon(icon, color: BrandTokens.white, size: 20)))),
      );
}
