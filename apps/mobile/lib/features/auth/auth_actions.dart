import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/device_settings.dart';
import '../../core/providers.dart';

/// Ends the session and removes everything stored for it on this device.
Future<void> signOutAndClear(WidgetRef ref) async {
  await ref.read(authRepositoryProvider).signOut();
  await ref.read(deviceSettingsProvider.notifier).clear();
}
