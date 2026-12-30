import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/storage/offline_cache.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'history_providers.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'offline_widgets.dart';

/// Every entry, however old, grouped by day. More load while scrolling.
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  api.Category? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(historyProvider(_category));
    final foods = foodNames(ref.watch(foodCatalogProvider).value);
    final modes = modeNames(ref.watch(transportCatalogProvider).value);
    // A failed refresh must not leave a list that looks up to date.
    final error = history.error;
    final value = history.value;
    void retry() => ref.invalidate(historyProvider(_category));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (category, label) in [
                    (null, l10n.historyAll),
                    (api.Category.food, l10n.categoryFood),
                    (api.Category.transport, l10n.categoryTransport),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: StaleNotice(CacheEntry.history),
            ),
            Expanded(
              child: error != null
                  ? ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        ErrorBanner(
                          error is AppFailure ? error : AppFailure.unknown,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: retry,
                          child: Text(l10n.retry),
                        ),
                      ],
                    )
                  : value == null
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async {
                        retry();
                        try {
                          await ref.read(historyProvider(_category).future);
                        } on AppFailure {
                          // The page shows it.
                        }
                      },
                      child: _list(l10n, value, foods, modes),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    AppLocalizations l10n,
    History history,
    Map<String, api.LocalizedName> foods,
    Map<String, api.LocalizedName> modes,
  ) {
    final entries = history.entries;
    return ListView.builder(
      // Another filter starts at the top.
      key: PageStorageKey(_category),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: entries.length + 1,
      itemBuilder: (context, index) {
        if (index == entries.length) return _footer(l10n, history);
        final entry = entries[index];
        final day = dayOf(entry.localDate);
        final startsDay =
            index == 0 || dayOf(entries[index - 1].localDate) != day;
        final tile = EntryTile(entry: entry, foods: foods, modes: modes);
        if (!startsDay) return tile;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                header: true,
                child: Text(
                  dayText(context, day),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
            tile,
          ],
        );
      },
    );
  }

  /// Built only when the user comes near the end, which loads the next page.
  Widget _footer(AppLocalizations l10n, History history) {
    void more() => ref.read(historyProvider(_category).notifier).loadMore();
    final failure = history.moreFailure;
    Widget child;
    if (failure != null) {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErrorBanner(failure),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: more, child: Text(l10n.retry)),
        ],
      );
    } else if (history.nextCursor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) more();
      });
      child = const Center(child: CircularProgressIndicator());
    } else {
      child = Text(
        history.offline
            ? l10n.historyOffline
            : history.entries.isEmpty
            ? l10n.historyEmpty
            : l10n.historyEnd,
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: child,
    );
  }
}
