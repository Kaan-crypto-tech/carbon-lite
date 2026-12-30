import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'offline_widgets.dart';
import 'pending_queue.dart';
import 'template_text.dart';

/// Opens the form of a waiting entry.
class PendingTile extends ConsumerWidget {
  const PendingTile(this.entry, {this.showDay = false, super.key});

  final PendingEntry entry;
  final bool showDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refused = entry.rejection != null;
    final error = Theme.of(context).colorScheme.error;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        refused ? Icons.error_outline : Icons.schedule_send_outlined,
        color: refused ? error : null,
      ),
      title: Text(
        templateText(
          context,
          entry.template,
          foods: foodNames(ref.watch(foodCatalogProvider).value),
          modes: modeNames(ref.watch(transportCatalogProvider).value),
        ),
      ),
      subtitle: Text(
        [
          if (showDay) dayText(context, entry.day),
          pendingText(context, entry, dayOf(ref.read(clockProvider)())),
        ].join('\n'),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(entry.template.path, extra: entry),
    );
  }
}

/// Every entry that has not reached the server.
class PendingPage extends ConsumerStatefulWidget {
  const PendingPage({super.key});

  @override
  ConsumerState<PendingPage> createState() => _PendingPageState();
}

class _PendingPageState extends ConsumerState<PendingPage> {
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      await ref.read(pendingQueueProvider.notifier).send();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(pendingQueueProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pendingTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(entries.isEmpty ? l10n.pendingEmpty : l10n.pendingHelp),
            const SizedBox(height: 8),
            for (final entry in entries) PendingTile(entry, showDay: true),
            if (entries.any((entry) => entry.rejection == null)) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _send,
                child: Text(l10n.pendingSend),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
