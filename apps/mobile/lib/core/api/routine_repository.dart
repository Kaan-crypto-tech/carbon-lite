import 'package:carbonlite_api/api.dart' as api;

import 'api_gateway.dart';

/// Favourites and weekly routines: templates, never entries.
abstract class RoutineRepository {
  Future<List<api.RoutineResponse>> list();

  Future<api.RoutineResponse> create(api.RoutineCreate request);

  Future<api.RoutineResponse> update(String id, api.RoutineUpdate request);

  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  });
}

class ApiRoutineRepository implements RoutineRepository {
  ApiRoutineRepository(this._gateway);

  final ApiGateway _gateway;

  @override
  Future<List<api.RoutineResponse>> list() async =>
      (await _gateway.call(() => _gateway.routines.listRoutines())).items;

  @override
  Future<api.RoutineResponse> create(api.RoutineCreate request) =>
      _gateway.call(() => _gateway.routines.createRoutine(request));

  @override
  Future<api.RoutineResponse> update(String id, api.RoutineUpdate request) =>
      _gateway.call(() => _gateway.routines.updateRoutine(id, request));

  @override
  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  }) async {
    await _gateway.call(() async {
      await _gateway.routines.deleteRoutine(id, operationId, expectedRevision);
      return true;
    });
  }
}
