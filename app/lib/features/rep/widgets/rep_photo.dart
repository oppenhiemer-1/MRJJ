import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_tokens.dart';
import '../../../data/local/local_db.dart';
import '../../../data/providers.dart';

final _remotePhotoProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, id) => ref.watch(adminApiProvider).photo(id));

/// A store or visit photo: the local file when this phone took it, otherwise the uploaded copy.
class RepPhoto extends ConsumerWidget {
  const RepPhoto({super.key, required this.photo, this.fit = BoxFit.cover});

  final LocalPhoto? photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const placeholder = ColoredBox(color: BrandTokens.ink3, child: Center(child: Icon(Icons.storefront, size: 48, color: BrandTokens.dim)));
    final p = photo;
    if (p == null) return placeholder;
    if (p.localPath != null && File(p.localPath!).existsSync()) return Image.file(File(p.localPath!), fit: fit);
    if (!p.uploaded) return placeholder;
    return ref.watch(_remotePhotoProvider(p.id)).maybeWhen(data: (b) => Image.memory(b, fit: fit), orElse: () => placeholder);
  }
}
