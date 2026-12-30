import 'package:carbonlite_api/api.dart' as api;

import 'api_gateway.dart';

/// The food catalog and the user's logged entries.
///
/// Days are midnight UTC values that stand for a calendar date, so converting
/// them can never move an entry to another day.
abstract class ConsumptionRepository {
  Future<api.FoodCatalog> getFoodCatalog();

  Future<api.TransportCatalog> getTransportCatalog();

  /// Airports by code, name, city or region. Needs at least two characters.
  Future<List<api.Airport>> searchAirports(String query);

  /// Entries from [start] up to, but not including, [end], newest first.
  Future<List<api.ActivityResponse>> list(DateTime start, DateTime end);

  /// One page of all entries, newest day first. [cursor] is the `nextCursor`
  /// of the page before, with the same [category].
  Future<api.ActivityPage> history({api.Category? category, String? cursor});

  /// The estimated totals from [start] up to, but not including, [end].
  Future<List<api.DayFootprint>> footprints(DateTime start, DateTime end);

  Future<api.ActivityResponse> create(api.ActivityCreate request);

  Future<api.ActivityResponse> update(String id, api.ActivityUpdate request);

  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  });
}

class ApiConsumptionRepository implements ConsumptionRepository {
  ApiConsumptionRepository(this._gateway);

  final ApiGateway _gateway;

  @override
  Future<api.FoodCatalog> getFoodCatalog() =>
      _gateway.call(() => _gateway.catalogs.getFoodCatalog());

  @override
  Future<api.TransportCatalog> getTransportCatalog() =>
      _gateway.call(() => _gateway.catalogs.getTransportCatalog());

  @override
  Future<List<api.Airport>> searchAirports(String query) async {
    final result = await _gateway.call(
      () => _gateway.catalogs.searchAirports(query),
    );
    return result.items;
  }

  @override
  Future<List<api.ActivityResponse>> list(DateTime start, DateTime end) async {
    assert(start.isUtc && end.isUtc, 'days are midnight UTC');
    final result = await _gateway.call(
      () => _gateway.consumption.listActivities(start, end),
    );
    return result.items;
  }

  @override
  Future<api.ActivityPage> history({api.Category? category, String? cursor}) =>
      _gateway.call(
        () => _gateway.consumption.listHistory(
          category: category,
          cursor: cursor,
        ),
      );

  @override
  Future<List<api.DayFootprint>> footprints(
    DateTime start,
    DateTime end,
  ) async {
    assert(start.isUtc && end.isUtc, 'days are midnight UTC');
    final result = await _gateway.call(
      () => _gateway.footprints.listFootprints(start, end),
    );
    return result.items;
  }

  @override
  Future<api.ActivityResponse> create(api.ActivityCreate request) =>
      _gateway.call(() => _gateway.consumption.createActivity(request));

  @override
  Future<api.ActivityResponse> update(String id, api.ActivityUpdate request) =>
      _gateway.call(() => _gateway.consumption.updateActivity(id, request));

  @override
  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  }) async {
    await _gateway.call(() async {
      await _gateway.consumption.deleteActivity(
        id,
        operationId,
        expectedRevision,
      );
      return true;
    });
  }
}
