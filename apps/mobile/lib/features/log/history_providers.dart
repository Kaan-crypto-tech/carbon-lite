import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';

/// The pages loaded so far.
class History {
  const History({
    required this.entries,
    required this.nextCursor,
    this.loadingMore = false,
    this.moreFailure,
  });

  final List<api.ActivityResponse> entries;

  /// Null at the end.
  final String? nextCursor;
  final bool loadingMore;
  final AppFailure? moreFailure;
}

/// All entries of one category, or of every category for null.
class HistoryController extends AsyncNotifier<History> {
  HistoryController(this.category);

  final api.Category? category;

  /// How many entries were on screen. After a change the same length is
  /// loaded again, so the user keeps their place.
  int _wanted = 1;

  /// Answers for an earlier version of the list are dropped.
  int _version = 0;

  @override
  Future<History> build() async {
    _version++;
    // Never show one account's entries to the next one.
    await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
    var history = const History(entries: [], nextCursor: null);
    do {
      history = await _next(history);
    } while (history.nextCursor != null && history.entries.length < _wanted);
    return history;
  }

  Future<History> _next(History current) async {
    final page = await ref
        .read(consumptionRepositoryProvider)
        .history(category: category, cursor: current.nextCursor);
    // An entry moved to an older day meanwhile may come a second time.
    final known = {for (final entry in current.entries) entry.id};
    return History(
      entries: [
        ...current.entries,
        for (final entry in page.items)
          if (!known.contains(entry.id)) entry,
      ],
      nextCursor: page.nextCursor,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        state.isLoading ||
        current.loadingMore ||
        current.nextCursor == null) {
      return;
    }
    final version = _version;
    void show(History history) {
      if (ref.mounted && version == _version) state = AsyncData(history);
    }

    show(
      History(
        entries: current.entries,
        nextCursor: current.nextCursor,
        loadingMore: true,
      ),
    );
    try {
      final next = await _next(current);
      if (version == _version) _wanted = next.entries.length;
      show(next);
    } on AppFailure catch (failure) {
      show(
        History(
          entries: current.entries,
          nextCursor: current.nextCursor,
          moreFailure: failure,
        ),
      );
    }
  }
}

final historyProvider = AsyncNotifierProvider.autoDispose
    .family<HistoryController, History, api.Category?>(HistoryController.new);
