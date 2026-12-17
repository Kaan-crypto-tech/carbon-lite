import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/device_settings.dart';
import '../../core/providers.dart';
import '../survey/survey_providers.dart';
import 'age_gate_page.dart';

/// Ends the session and removes everything stored for it on this device.
Future<void> signOutAndClear(WidgetRef ref) async {
  // Ending the session closes the calling page, after which its ref is invalid.
  // So everything needed is read first.
  final auth = ref.read(authRepositoryProvider);
  final settings = ref.read(deviceSettingsProvider.notifier);
  final drafts = ref.read(surveyDraftStoreProvider);
  ref.read(pendingAgeBandProvider.notifier).set(null);
  await auth.signOut();
  await settings.clear();
  await drafts.clear();
}
