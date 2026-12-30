import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/storage/offline_cache.dart';
import '../../l10n/app_localizations.dart';
import '../log/day_widgets.dart';
import '../log/log_providers.dart';
import '../log/log_text.dart';
import '../log/offline_widgets.dart';

/// The estimated footprint of one day (DES-005): what the logged entries add
/// up to, and what is missing from that number.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final day = ref.watch(selectedDayProvider);
    final footprint = ref.watch(dayFootprintProvider(day));
    final error = footprint.error;
    void retry() => invalidateDays(ref.invalidate);
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          retry();
          try {
            await ref.read(dayFootprintProvider(day).future);
          } on AppFailure {
            // The page shows it.
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.homeTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            DayBar(day: day),
            const StaleNotice(CacheEntry.footprints),
            const PendingNotice(),
            const SizedBox(height: 8),
            if (error != null) ...[
              ErrorBanner(error is AppFailure ? error : AppFailure.unknown),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: retry, child: Text(l10n.retry)),
            ] else if (!footprint.hasValue)
              const Center(child: CircularProgressIndicator())
            else if (footprint.requireValue == null)
              Text(l10n.homeNotOnPhone)
            else
              _TotalCard(footprint.requireValue!),
            const SizedBox(height: 16),
            const AddEntryButtons(),
            if (error == null && footprint.value != null)
              ..._details(context, l10n, footprint.requireValue!),
          ],
        ),
      ),
    );
  }

  List<Widget> _details(
    BuildContext context,
    AppLocalizations l10n,
    api.DayFootprint footprint,
  ) => [
    const SizedBox(height: 16),
    Semantics(
      header: true,
      child: Text(
        l10n.homeCategories,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
    for (final category in footprint.categories)
      _CategoryTile(category: category, footprint: footprint),
    const SizedBox(height: 8),
    Text(l10n.homeScope, style: Theme.of(context).textTheme.bodySmall),
    ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(l10n.homeSources),
      children: [
        Text(l10n.homeMethod),
        for (final source in footprint.sources) ...[
          const SizedBox(height: 8),
          Text(
            l10n.resultSource(
              source.source_,
              source.geography,
              '${source.referenceYear}',
            ),
          ),
        ],
      ],
    ),
  ];
}

class _TotalCard extends StatelessWidget {
  const _TotalCard(this.footprint);

  final api.DayFootprint footprint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kg = footprint.kgCo2e;
    final heading = switch (footprint.status) {
      api.TotalStatus.empty => null,
      api.TotalStatus.calculated => l10n.homeTotal,
      api.TotalStatus.partial => l10n.homePartial,
      api.TotalStatus.uncomputable => l10n.homeUncomputable,
    };
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (heading == null)
              Text(l10n.homeEmpty)
            else
              Text(heading, style: theme.textTheme.titleMedium),
            if (kg != null)
              Text(kgText(context, kg), style: theme.textTheme.headlineMedium),
            if (footprint.uncomputableCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                l10n.homeMissing(
                  footprint.uncomputableCount,
                  footprint.entryCount,
                ),
              ),
              for (final missing in footprint.missing)
                Text(
                  l10n.homeReason(
                    missing.count,
                    reasonText(l10n, missing.reason),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
            ],
            if (footprint.approximateCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                l10n.homeApproximate(footprint.approximateCount),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One category. Its share is shown only when every entry has a result: a
/// share of a partial total would be misleading.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.footprint});

  final api.CategoryTotal category;
  final api.DayFootprint footprint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, name) = switch (category.category) {
      api.Category.food => (Icons.restaurant_outlined, l10n.categoryFood),
      api.Category.transport => (
        Icons.directions_outlined,
        l10n.categoryTransport,
      ),
    };
    final kg = category.kgCo2e;
    final total = footprint.kgCo2e;
    final share =
        footprint.status == api.TotalStatus.calculated &&
            kg != null &&
            total != null &&
            total > 0
        ? kg / total
        : null;
    final result = switch (category.status) {
      api.TotalStatus.empty => l10n.homeCategoryEmpty,
      api.TotalStatus.uncomputable => l10n.homeUncomputable,
      api.TotalStatus.partial => '${l10n.homePartial}: ${kgText(context, kg!)}',
      api.TotalStatus.calculated => kgText(context, kg!),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category.entryCount == 0
                ? result
                : '$result · ${l10n.homeEntries(category.entryCount)}',
          ),
          if (share != null) ...[
            const SizedBox(height: 4),
            ExcludeSemantics(child: LinearProgressIndicator(value: share)),
            Text(l10n.homeShare(numberText(context, share * 100, decimals: 0))),
          ],
        ],
      ),
      trailing: category.entryCount == 0
          ? null
          : Tooltip(
              message: l10n.homeOpenLog,
              child: const Icon(Icons.chevron_right),
            ),
      onTap: category.entryCount == 0 ? null : () => context.go('/log'),
    );
  }
}
