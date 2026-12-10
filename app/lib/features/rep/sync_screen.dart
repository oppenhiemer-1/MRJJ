import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/providers.dart';
import 'privacy_screen.dart';
import 'rep_providers.dart';
import 'tracking/shift_tracker.dart';
import 'widgets/rep_ui.dart';

/// Stitch screen 12: last sync, drop with pending count, Sync now, counts by type, failed items (plan 10.8).
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final counts = ref.watch(syncCountsProvider).value ?? const SyncCounts();
    final last = ref.watch(lastSyncProvider).value;
    final sync = ref.watch(syncControllerProvider);
    final error = sync.last?.error;
    final user = ref.watch(repUserProvider);

    Future<void> run() async {
      final r = await ref.read(syncControllerProvider.notifier).run();
      if (context.mounted) repSnack(context, r.error == null ? l.repSyncDone : context.errorText(r.error!), error: r.error != null);
    }

    Widget count(int n, String label) => Expanded(
          child: RepCard(
            padding: const EdgeInsets.symmetric(vertical: RepTokens.md, horizontal: RepTokens.sm),
            child: Column(children: [
              Text(context.n(n), style: RepText.headlineLg(BrandTokens.yellow)),
              const SizedBox(height: RepTokens.xs),
              Text(label, textAlign: TextAlign.center, style: RepText.labelSm(BrandTokens.mute)),
            ]),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, RepTokens.xl),
      children: [
        Row(children: [
          Expanded(child: Text(l.repSyncTitle, style: RepText.headlineLg())),
          Text(l.repLastSync(last == null ? l.none : context.time(last)), style: RepText.body()),
        ]),
        const SizedBox(height: RepTokens.section),
        RepCard(
          padding: const EdgeInsets.all(RepTokens.xl),
          child: Column(children: [
            const _Drop(),
            const SizedBox(height: RepTokens.md),
            Text(context.n(counts.total), style: RepText.display()),
            Text(l.repPendingItems, style: RepText.label(BrandTokens.mute)),
            if (error != null) ...[
              const SizedBox(height: RepTokens.sm),
              Text(context.errorText(error), textAlign: TextAlign.center, style: RepText.labelSm(BrandTokens.danger)),
            ],
            const SizedBox(height: RepTokens.lg),
            RepButton(label: l.repSyncNow, icon: Icons.sync, busy: sync.running, onPressed: run),
          ]),
        ),
        const SizedBox(height: RepTokens.section),
        Row(children: [
          count(counts.stores, l.repPendingStores),
          const SizedBox(width: RepTokens.sm),
          count(counts.visits, l.repPendingVisits),
          const SizedBox(width: RepTokens.sm),
          count(counts.photos, l.repPendingPhotos),
        ]),
        if (counts.failed.isNotEmpty) ...[
          const SizedBox(height: RepTokens.section),
          RepSectionHeader(title: l.repFailedItems),
          const SizedBox(height: RepTokens.md),
          for (final f in counts.failed) ...[
            RepCard(
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Flexible(child: Text(_entityLabel(context, f.entity), style: RepText.title())),
                      const SizedBox(width: RepTokens.sm),
                      RepPill(label: l.repFailed, color: BrandTokens.danger),
                    ]),
                    const SizedBox(height: RepTokens.xs),
                    Text(_reason(f.error), maxLines: 2, overflow: TextOverflow.ellipsis, style: RepText.body()),
                  ]),
                ),
                const SizedBox(width: RepTokens.sm),
                RepButton(
                  label: l.retry,
                  expand: false,
                  height: 40,
                  kind: RepButtonKind.dark,
                  onPressed: () => ref.read(syncControllerProvider.notifier).retryFailed(),
                ),
              ]),
            ),
            const SizedBox(height: RepTokens.sm),
          ],
        ],
        const SizedBox(height: RepTokens.section * 2),
        RepCard(
          child: Row(children: [
            const Icon(Icons.person_outline, color: BrandTokens.mute),
            const SizedBox(width: RepTokens.sm),
            Expanded(child: Text(user.fullName, style: RepText.title())),
            TextButton(
              onPressed: () async {
                if (counts.total > 0 && !await _confirmLogout(context, counts.total)) return;
                await ref.read(trackingStoreProvider).endShift(); // no tracking without a signed-in rep
                await ref.read(sessionProvider.notifier).logout();
              },
              child: Text(l.logout, style: RepText.label(BrandTokens.danger)),
            ),
          ]),
        ),
        const SizedBox(height: RepTokens.sm),
        const Center(child: PrivacyLink()),
      ],
    );
  }

  /// Outbox errors are stored as "code: message"; the rep only needs the message.
  static String _reason(String? e) {
    if (e == null) return '';
    final i = e.indexOf(': ');
    return i < 0 ? e : e.substring(i + 2);
  }

  static String _entityLabel(BuildContext context, String table) => switch (table) {
        'stores' => context.l.repPendingStores,
        'visits' => context.l.repPendingVisits,
        'photos' => context.l.repPendingPhotos,
        'tasks' => context.l.repTabTasks,
        _ => context.l.repContacts,
      };

  static Future<bool> _confirmLogout(BuildContext context, int pending) async {
    final l = context.l;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrandTokens.ink2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RepTokens.radiusCard), side: const BorderSide(color: BrandTokens.line, width: 2)),
        title: Text(l.logout, style: RepText.headline()),
        content: Text(l.repLogoutPending(ctx.n(pending)), style: RepText.bodyLg(BrandTokens.mute)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel, style: RepText.label())),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.logout, style: RepText.label(BrandTokens.danger))),
        ],
      ),
    );
    return ok ?? false;
  }
}

/// Orange drop on a yellow disc (design sync card).
class _Drop extends StatelessWidget {
  const _Drop();

  @override
  Widget build(BuildContext context) => Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: BrandTokens.yellow,
          border: Border.all(color: BrandTokens.line, width: RepTokens.border),
          boxShadow: const [BoxShadow(color: BrandTokens.line, offset: Offset(RepTokens.shadow, RepTokens.shadow))],
        ),
        child: const Icon(Icons.water_drop, size: 48, color: BrandTokens.orange),
      );
}
