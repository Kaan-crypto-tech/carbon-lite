import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/storage/offline_cache.dart';
import '../../l10n/app_localizations.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'pending_queue.dart';

/// Says that what is on screen comes from the phone, and how old it is.
class StaleNotice extends ConsumerWidget {
  const StaleNotice(this.entry, {super.key});

  final CacheEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAt = ref.watch(stalenessProvider)[entry]?.toLocal();
    if (savedAt == null) return const SizedBox.shrink();
    final locale = localeName(context);
    final today = dayOf(ref.read(clockProvider)());
    final time = DateFormat.Hm(locale).format(savedAt);
    return _Notice(
      icon: Icons.cloud_off_outlined,
      text: AppLocalizations.of(context).offlineNotice(
        dayOf(savedAt) == today
            ? time
            : '${DateFormat.MMMd(locale).format(savedAt)} $time',
      ),
    );
  }
}

/// How many entries wait on the phone. Opens the list of them.
class PendingNotice extends ConsumerWidget {
  const PendingNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(pendingQueueProvider).value ?? const [];
    if (entries.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final refused = entries.where((entry) => entry.rejection != null).length;
    return _Notice(
      icon: refused > 0 ? Icons.error_outline : Icons.schedule_send_outlined,
      color: refused > 0 ? Theme.of(context).colorScheme.error : null,
      text: refused > 0
          ? l10n.pendingRefused(refused)
          : l10n.pendingWaiting(entries.length),
      onTap: () => context.push('/log/pending'),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.text,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

/// The state of a waiting entry in words.
String pendingText(BuildContext context, PendingEntry entry, DateTime today) {
  final l10n = AppLocalizations.of(context);
  final rejection = entry.rejection;
  if (rejection != null) {
    return '${l10n.pendingNotSent} ${failureText(l10n, AppFailure(rejection))}';
  }
  final lastDay = entry.day.add(const Duration(days: editWindowDays));
  // Only when it starts to matter.
  return lastDay.difference(today).inDays <= 3
      ? l10n.pendingDeadline(dayText(context, lastDay))
      : l10n.pendingState;
}
