import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which app this build runs as: the Windows admin app or the phone rep app (plan 2).
/// The Windows build can preview the rep app with the `--rep` launch argument.
enum AppMode { admin, rep }

final appModeProvider = Provider<AppMode>((_) => Platform.isIOS || Platform.isAndroid ? AppMode.rep : AppMode.admin);
