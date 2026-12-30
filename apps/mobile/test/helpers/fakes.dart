import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:carbonlite_api/api.dart' as api;
import 'package:carbonlite/core/api/account_repository.dart';
import 'package:carbonlite/core/api/consumption_repository.dart';
import 'package:carbonlite/core/api/onboarding_repository.dart';
import 'package:carbonlite/core/api/patches.dart';
import 'package:carbonlite/core/api/routine_repository.dart';
import 'package:carbonlite/core/auth/auth_repository.dart';
import 'package:carbonlite/core/config.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/core/providers.dart';
import 'package:carbonlite/core/storage/offline_cache.dart';
import 'package:carbonlite/core/storage/secure_store.dart';
import 'package:carbonlite/app/app.dart';
import 'package:carbonlite/features/onboarding/timezone_providers.dart';
import 'package:carbonlite/features/survey/survey_draft.dart';
import 'package:carbonlite/features/survey/survey_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements AuthRepository {
  FakeAuth({this._session});

  AuthSession? _session;
  final _controller = StreamController<AuthSession?>.broadcast();
  final calls = <String>[];
  AppFailure? signInFailure;
  bool refreshResult = false;

  /// Thrown by refresh(), for example when the server cannot be reached.
  AppFailure? refreshFailure;

  /// Time between ending the session and finishing sign-out, as on a phone.
  Duration signOutDelay = Duration.zero;

  /// The same user with a new access token, as after an hourly renewal.
  void renewToken() => _emit(
    const AuthSession(
      userId: 'user-1',
      email: 'synthetic@example.test',
      accessToken: 'token-2',
    ),
  );

  static const user = AuthSession(
    userId: 'user-1',
    email: 'synthetic@example.test',
    accessToken: 'token',
  );

  void _emit(AuthSession? session) {
    _session = session;
    _controller.add(session);
  }

  @override
  AuthSession? get currentSession => _session;

  @override
  Stream<AuthSession?> get sessionChanges async* {
    yield _session;
    yield* _controller.stream;
  }

  @override
  bool get googleAvailable => false;

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async => calls.add('signUp:$email');

  @override
  Future<void> verifySignUpCode({
    required String email,
    required String code,
  }) async {
    calls.add('verify:$code');
    if (code != '123456') {
      throw const AppFailure(FailureKind.invalidCode, code: 'OTP_EXPIRED');
    }
    _emit(user);
  }

  @override
  Future<void> resendSignUpCode(String email) async => calls.add('resend');

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    if (signInFailure != null) throw signInFailure!;
    _emit(user);
  }

  @override
  Future<void> signInWithGoogle() async => throw AppFailure.unknown;

  @override
  Future<bool> refresh() async {
    calls.add('refresh');
    if (refreshFailure != null) throw refreshFailure!;
    return refreshResult;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _emit(null);
    if (signOutDelay > Duration.zero) await Future<void>.delayed(signOutDelay);
  }
}

/// Encrypted storage that outlives an app restart in a test.
class FakeSecureStore implements SecureStore {
  final values = <String, String>{};
  bool failing = false;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failing) throw Exception('synthetic storage failure');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakeAccount implements AccountRepository {
  bool offline = false;
  api.ProfileResponse profile = api.ProfileResponse(
    ageBand: null,
    city: null,
    countryCode: null,
    language: null,
    revision: 0,
    timezone: null,
    updatedAt: null,
  );
  api.PreferencesResponse preferences = api.PreferencesResponse(
    reminderEnabled: true,
    reminderTime: null,
    reminderWeekday: null,
    revision: 0,
    theme: api.Theme.system,
    updatedAt: null,
  );
  final saved = <Map<String, dynamic>>[];
  bool deleted = false;
  bool conflictOnce = false;

  /// Server response time for loading the profile.
  Duration loadDelay = Duration.zero;

  @override
  Future<api.ProfileResponse> getProfile() async {
    if (loadDelay > Duration.zero) await Future<void>.delayed(loadDelay);
    if (offline) throw AppFailure.network;
    return profile;
  }

  @override
  Future<api.PreferencesResponse> getPreferences() async =>
      offline ? throw AppFailure.network : preferences;

  @override
  Future<api.ProfileResponse> saveProfile(ProfilePatch patch) async {
    if (conflictOnce) {
      conflictOnce = false;
      throw const AppFailure(FailureKind.conflict, code: 'REVISION_CONFLICT');
    }
    saved.add(patch.toJson());
    profile = api.ProfileResponse(
      ageBand: patch.ageBandValue?.value ?? profile.ageBand,
      city: patch.cityValue != null ? patch.cityValue!.value : profile.city,
      countryCode: patch.countryCodeValue?.value ?? profile.countryCode,
      language: patch.languageValue?.value ?? profile.language,
      revision: profile.revision + 1,
      timezone: patch.timezoneValue?.value ?? profile.timezone,
      updatedAt: DateTime.utc(2026, 12, 16),
    );
    return profile;
  }

  @override
  Future<api.PreferencesResponse> savePreferences(
    PreferencesPatch patch,
  ) async {
    saved.add(patch.toJson());
    preferences = api.PreferencesResponse(
      reminderEnabled:
          patch.reminderEnabledValue?.value ?? preferences.reminderEnabled,
      reminderTime: preferences.reminderTime,
      reminderWeekday: preferences.reminderWeekday,
      revision: preferences.revision + 1,
      theme: patch.themeValue?.value ?? preferences.theme,
      updatedAt: DateTime.utc(2026, 12, 16),
    );
    return preferences;
  }

  @override
  Future<List<api.ConsentResponse>> listConsents(api.Language locale) async => [
    for (final purpose in api.ConsentPurpose.values)
      api.ConsentResponse(
        availableDocument: null,
        changedAt: null,
        granted: false,
        grantedVersion: null,
        purpose: purpose,
      ),
  ];

  @override
  Future<api.ConsentResponse> grantConsent(
    api.ConsentPurpose purpose,
    String documentId,
    api.Language locale,
  ) => throw UnimplementedError();

  @override
  Future<api.ConsentResponse> withdrawConsent(
    api.ConsentPurpose purpose,
    api.Language locale,
  ) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async => deleted = true;
}

/// The real survey content, as the backend serves it.
api.SurveyDefinition loadSurvey({String id = 'survey-v1'}) {
  final json = jsonDecode(
    File(
      '../../backend/app/modules/onboarding/definitions/'
      'onboarding_v1.json',
    ).readAsStringSync(),
  ) as Map<String, dynamic>;
  return api.SurveyDefinition.fromJson({
    ...json,
    'id': id,
    'published_at': '2026-12-17T00:00:00Z',
  })!;
}

class FakeOnboarding implements OnboardingRepository {
  /// By default the survey was already submitted, as for most existing users.
  FakeOnboarding({bool submitted = true}) {
    if (submitted) {
      current = _response(survey.id, [
        api.Answer(questionKey: 'food.groups', choices: null, unknown: true),
      ]);
    }
  }

  bool offline = false;
  api.SurveyDefinition survey = loadSurvey();
  api.SurveyResponse? current;
  final submissions = <api.ResponseSubmission>[];

  /// Thrown once by the next call of the matching method.
  AppFailure? submitFailure;
  AppFailure? statusFailure;
  AppFailure? definitionFailure;

  api.SurveyResponse _response(String definitionId, List<api.Answer> answers) =>
      api.SurveyResponse(
        id: 'response-${submissions.length}',
        definitionId: definitionId,
        surveyKey: survey.surveyKey,
        version: survey.version,
        submittedAt: DateTime.utc(2026, 12, 17),
        answers: answers,
      );

  @override
  Future<api.SurveyDefinition> getDefinition() async {
    final failure = definitionFailure;
    definitionFailure = null;
    if (failure != null) throw failure;
    return survey;
  }

  @override
  Future<api.SurveyResponse?> getCurrentResponse() async {
    if (offline) throw AppFailure.network;
    final failure = statusFailure;
    statusFailure = null;
    if (failure != null) throw failure;
    return current;
  }

  @override
  Future<api.SurveyResponse> submit(
    String definitionId,
    List<api.Answer> answers,
  ) async {
    final failure = submitFailure;
    submitFailure = null;
    if (failure != null) throw failure;
    submissions.add(
      api.ResponseSubmission(definitionId: definitionId, answers: answers),
    );
    return current = _response(definitionId, answers);
  }
}

api.Food _food(
  String key,
  String tr,
  String en,
  api.FoodBasis basis, [
  double? portion,
]) => api.Food(
  key: key,
  name: api.LocalizedName(tr: tr, en: en),
  basis: basis,
  portionMassG: portion,
  calculable: false,
);

/// Behaves like the server: revisions, retries and the double-counting rule.
class FakeConsumption implements ConsumptionRepository {
  final entries = <api.ActivityResponse>[];
  final creates = <api.ActivityCreate>[];
  final updates = <api.ActivityUpdate>[];
  final deletes = <String>[];
  final _operations = <String>{};

  /// Thrown once by the next change, before or after it is stored.
  AppFailure? failure;
  bool failAfterSaving = false;

  /// No request arrives.
  bool offline = false;

  /// Server response time for the lists.
  Duration listDelay = Duration.zero;

  void _connect() {
    if (offline) throw AppFailure.network;
  }

  AppFailure? listFailure;
  api.EstimatedResult result = unknownResult;

  static final unknownResult = api.EstimatedResult(
    status: api.ResultStatus.uncomputable,
    method: api.CalculationMethod.emissionFactor,
    kgCo2e: null,
    reason: api.UncomputableReason.missingFactor,
    factor: null,
    methodVersion: 1,
    calculatedAt: DateTime.utc(2026, 12, 21),
  );

  @override
  Future<api.FoodCatalog> getFoodCatalog() async =>
      offline ? throw AppFailure.network : _foodCatalog;

  static final _foodCatalog = api.FoodCatalog(
    groups: [
      api.FoodGroup(
        key: 'fish_seafood',
        name: api.LocalizedName(tr: 'Balık', en: 'Fish'),
        foods: [
          _food('horse_mackerel', 'İstavrit', 'Horse mackerel', .raw),
          _food('salmon', 'Somon', 'Salmon', .cooked, 150),
        ],
      ),
      api.FoodGroup(
        key: 'fruit',
        name: api.LocalizedName(tr: 'Meyveler', en: 'Fruit'),
        foods: [_food('apple', 'Elma', 'Apple', .raw, 150)],
      ),
    ],
  );

  @override
  Future<api.TransportCatalog> getTransportCatalog() async =>
      offline ? throw AppFailure.network : transportCatalog;

  static final petrol = api.CarFuel(
    key: 'petrol',
    name: api.LocalizedName(tr: 'Benzin', en: 'Petrol'),
    consumptionUnit: api.ConsumptionUnit.lPer100km,
    calculable: false,
  );
  static final electric = api.CarFuel(
    key: 'electric',
    name: api.LocalizedName(tr: 'Elektrik', en: 'Electric'),
    consumptionUnit: api.ConsumptionUnit.kWhPer100km,
    calculable: false,
  );

  api.TransportCatalog transportCatalog = api.TransportCatalog(
    modes: [
      api.TransportMode(
        key: 'car',
        name: api.LocalizedName(tr: 'Araba', en: 'Car'),
        kind: api.TransportKind.car,
        maxOccupants: 9,
        fuels: [petrol, electric],
        calculable: false,
        comparable: true,
      ),
      api.TransportMode(
        key: 'motorcycle',
        name: api.LocalizedName(tr: 'Motosiklet', en: 'Motorcycle'),
        kind: api.TransportKind.vehicle,
        maxOccupants: 2,
        fuels: null,
        calculable: false,
        comparable: true,
      ),
      api.TransportMode(
        key: 'bus',
        name: api.LocalizedName(tr: 'Şehir içi otobüs', en: 'City bus'),
        kind: api.TransportKind.passenger,
        maxOccupants: null,
        fuels: null,
        calculable: false,
        comparable: true,
      ),
      api.TransportMode(
        key: 'walking',
        name: api.LocalizedName(tr: 'Yürüme', en: 'Walking'),
        kind: api.TransportKind.active,
        maxOccupants: null,
        fuels: null,
        calculable: true,
        comparable: false,
      ),
      api.TransportMode(
        key: 'plane',
        name: api.LocalizedName(tr: 'Uçak', en: 'Plane'),
        kind: api.TransportKind.flight,
        maxOccupants: null,
        fuels: null,
        calculable: false,
        comparable: false,
      ),
    ],
    cabins: [
      for (final (key, tr, en, domestic) in [
        ('economy', 'Ekonomi', 'Economy', true),
        ('business', 'Business', 'Business', true),
        ('first', 'First', 'First', false),
      ])
        api.CabinClass(
          key: key,
          name: api.LocalizedName(tr: tr, en: en),
          domestic: domestic,
          calculable: false,
        ),
    ],
  );

  static final airports = [
    for (final (iata, name, city, country) in [
      ('IST', 'İstanbul Airport', 'Istanbul', 'TR'),
      ('ESB', 'Esenboğa International Airport', 'Ankara', 'TR'),
      ('LHR', 'London Heathrow Airport', 'London', 'GB'),
    ])
      api.Airport(
        iata: iata,
        name: name,
        city: city,
        region: null,
        countryCode: country,
      ),
  ];
  final searches = <String>[];
  AppFailure? searchFailure;

  @override
  Future<List<api.Airport>> searchAirports(String query) async {
    searches.add(query);
    _connect();
    final failure = searchFailure;
    searchFailure = null;
    if (failure != null) throw failure;
    return [
      for (final airport in airports)
        if ('${airport.iata} ${airport.name} ${airport.city}'
            .toLowerCase()
            .contains(query.toLowerCase()))
          airport,
    ];
  }

  /// What the server would answer to `instead_of`.
  api.Comparison comparison = api.Comparison(
    status: api.ResultStatus.uncomputable,
    kgCo2e: null,
    reason: api.UncomputableReason.missingFactor,
    factor: null,
  );

  /// Stores a food entry or a trip, as the server would return it.
  void add(
    String id,
    Object detail, {
    int revision = 1,
    DateTime? day,
    api.EntryProvenance provenance = .userReported,
    String? routineId,
  }) {
    entries
      ..removeWhere((entry) => entry.id == id)
      ..add(
        api.ActivityResponse(
          id: id,
          localDate: day ?? DateTime.utc(2026, 12, 21),
          timezone: 'Europe/Istanbul',
          provenance: provenance,
          category: detail is api.FoodEntry
              ? api.Category.food
              : api.Category.transport,
          food: detail is api.FoodEntry
              ? api.FoodEntryResponse(
                  foodKey: detail.foodKey,
                  meal: detail.meal,
                  amount: detail.amount,
                  unit: detail.unit,
                  massG: detail.amount,
                )
              : null,
          transport: detail is api.TransportEntry
              ? api.TransportEntryResponse(
                  mode: detail.mode,
                  // The server measures a flight; 381 km is IST to ESB.
                  distanceKm: detail.distanceKm ?? 381,
                  fuel: detail.fuel,
                  consumption: detail.consumption,
                  occupants: detail.occupants,
                  flight: detail.flight == null
                      ? null
                      : api.FlightResponse(
                          origin: airports.singleWhere(
                            (a) => a.iata == detail.flight!.origin,
                          ),
                          destination: airports.singleWhere(
                            (a) => a.iata == detail.flight!.destination,
                          ),
                          cabin: detail.flight!.cabin,
                        ),
                  insteadOf: detail.insteadOf == null
                      ? null
                      : api.AlternativeResponse(
                          mode: detail.insteadOf!.mode,
                          fuel: detail.insteadOf!.fuel,
                          consumption: detail.insteadOf!.consumption,
                        ),
                )
              : null,
          result: result,
          comparison: detail is api.TransportEntry && detail.insteadOf != null
              ? comparison
              : null,
          routineId: routineId,
          revision: revision,
          updatedAt: DateTime.utc(2026, 12, 21),
        ),
      );
  }

  Future<void> _change(String operationId, void Function() apply) async {
    _connect();
    final pending = failure;
    failure = null;
    if (pending != null && !failAfterSaving) throw pending;
    if (_operations.add(operationId)) apply();
    if (pending != null) throw pending;
  }

  @override
  Future<List<api.ActivityResponse>> list(DateTime start, DateTime end) async {
    if (listDelay > Duration.zero) await Future<void>.delayed(listDelay);
    _connect();
    if (listFailure != null) throw listFailure!;
    return _between(start, end);
  }

  List<api.ActivityResponse> _between(DateTime start, DateTime end) {
    return [
      for (final entry in entries)
        if (!entry.localDate.isBefore(start) && entry.localDate.isBefore(end))
          entry,
    ];
  }

  /// Entries per page. The real server sends 50.
  int pageSize = 50;
  AppFailure? historyFailure;
  final historyRequests = <String?>[];

  @override
  Future<api.ActivityPage> history({
    api.Category? category,
    String? cursor,
  }) async {
    historyRequests.add(cursor);
    _connect();
    final failure = historyFailure;
    historyFailure = null;
    if (failure != null) throw failure;
    final rows = [
      for (final entry in entries)
        if (category == null || entry.category == category) entry,
    ]..sort((a, b) => b.localDate.compareTo(a.localDate));
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = start + pageSize;
    return api.ActivityPage(
      items: rows.skip(start).take(pageSize).toList(),
      nextCursor: end < rows.length ? '$end' : null,
    );
  }

  AppFailure? footprintFailure;

  /// Adds up the stored entries like the server.
  @override
  Future<List<api.DayFootprint>> footprints(
    DateTime start,
    DateTime end,
  ) async {
    _connect();
    if (footprintFailure != null) throw footprintFailure!;
    return [
      for (
        var day = start;
        day.isBefore(end);
        day = day.add(const Duration(days: 1))
      )
        _footprint(day),
    ];
  }

  api.DayFootprint _footprint(DateTime day) {
    final rows = _between(day, day.add(const Duration(days: 1)));
    (api.TotalStatus, double?, int) total(List<api.ActivityResponse> of) {
      final known = [for (final e in of) ?e.result.kgCo2e?.toDouble()];
      final status = of.isEmpty
          ? api.TotalStatus.empty
          : known.isEmpty
          ? api.TotalStatus.uncomputable
          : known.length < of.length
          ? api.TotalStatus.partial
          : api.TotalStatus.calculated;
      return (
        status,
        known.isEmpty ? null : known.fold<double>(0, (a, b) => a + b),
        of.length - known.length,
      );
    }

    final (status, kg, missing) = total(rows);
    final reasons = <api.UncomputableReason, int>{};
    for (final row in rows) {
      final reason = row.result.reason;
      if (reason != null) reasons[reason] = (reasons[reason] ?? 0) + 1;
    }
    return api.DayFootprint(
      localDate: day,
      status: status,
      kgCo2e: kg,
      entryCount: rows.length,
      uncomputableCount: missing,
      approximateCount: rows
          .where((e) => e.provenance == api.EntryProvenance.approximate)
          .length,
      categories: [
        for (final category in api.Category.values)
          () {
            final own = [
              for (final row in rows)
                if (row.category == category) row,
            ];
            final (status, kg, missing) = total(own);
            return api.CategoryTotal(
              category: category,
              status: status,
              kgCo2e: kg,
              entryCount: own.length,
              uncomputableCount: missing,
            );
          }(),
      ],
      missing: [
        for (final MapEntry(:key, :value) in reasons.entries)
          api.MissingResults(reason: key, count: value),
      ],
      sources: {
        for (final row in rows)
          if (row.result.factor case final factor?)
            factor.source_: api.SourceReference(
              source_: factor.source_,
              geography: factor.geography,
              referenceYear: factor.referenceYear,
            ),
      }.values.toList(),
    );
  }

  @override
  Future<api.ActivityResponse> create(api.ActivityCreate request) async {
    creates.add(request);
    await _change(
      request.operationId,
      () => add(
        request.id,
        (request.food ?? request.transport)!,
        day: request.localDate,
        provenance: request.provenance,
        routineId: request.routineId,
      ),
    );
    return entries.last;
  }

  @override
  Future<api.ActivityResponse> update(
    String id,
    api.ActivityUpdate request,
  ) async {
    updates.add(request);
    final current = entries.singleWhere((entry) => entry.id == id);
    if (current.revision != request.expectedRevision) {
      throw const AppFailure(FailureKind.conflict, code: 'REVISION_CONFLICT');
    }
    await _change(
      request.operationId,
      () => add(
        id,
        (request.food ?? request.transport)!,
        revision: current.revision + 1,
        day: request.localDate,
        provenance: request.provenance,
      ),
    );
    return entries.last;
  }

  @override
  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  }) async {
    deletes.add(operationId);
    await _change(
      operationId,
      () => entries.removeWhere((entry) => entry.id == id),
    );
  }
}

class FakeRoutines implements RoutineRepository {
  bool offline = false;
  final stored = <api.RoutineResponse>[];
  final creates = <api.RoutineCreate>[];
  final updates = <api.RoutineUpdate>[];

  /// Thrown once by the next change.
  AppFailure? failure;
  AppFailure? listFailure;

  void add(
    String id,
    String name, {
    api.FoodEntry? food,
    api.RoutineTransport? transport,
    List<int> weekdays = const [],
    api.EntryProvenance provenance = .userReported,
    int revision = 1,
    DateTime? createdAt,
  }) {
    stored
      ..removeWhere((routine) => routine.id == id)
      ..add(
        api.RoutineResponse(
          id: id,
          name: name,
          category: food != null ? .food : .transport,
          provenance: provenance,
          food: food,
          transport: transport,
          weekdays: weekdays,
          revision: revision,
          createdAt: createdAt ?? DateTime.utc(2026, 12),
          updatedAt: DateTime.utc(2026, 12),
        ),
      );
  }

  api.RoutineTransport? _transport(api.TransportEntry? trip) => trip == null
      ? null
      : api.RoutineTransport(
          mode: trip.mode,
          distanceKm: trip.distanceKm,
          fuel: trip.fuel,
          consumption: trip.consumption,
          occupants: trip.occupants,
          flight: null,
          insteadOf: null,
        );

  void _fail() {
    if (offline) throw AppFailure.network;
    final pending = failure;
    failure = null;
    if (pending != null) throw pending;
  }

  @override
  Future<List<api.RoutineResponse>> list() async {
    if (offline) throw AppFailure.network;
    if (listFailure != null) throw listFailure!;
    return [...stored];
  }

  @override
  Future<api.RoutineResponse> create(api.RoutineCreate request) async {
    creates.add(request);
    _fail();
    add(
      request.id,
      request.name,
      food: request.food,
      transport: _transport(request.transport),
      weekdays: request.weekdays,
      provenance: request.provenance,
    );
    return stored.last;
  }

  @override
  Future<api.RoutineResponse> update(
    String id,
    api.RoutineUpdate request,
  ) async {
    updates.add(request);
    _fail();
    add(
      id,
      request.name,
      food: request.food,
      transport: _transport(request.transport),
      weekdays: request.weekdays,
      provenance: request.provenance,
      revision: request.expectedRevision + 1,
    );
    return stored.last;
  }

  @override
  Future<void> delete(
    String id, {
    required String operationId,
    required int expectedRevision,
  }) async {
    _fail();
    stored.removeWhere((routine) => routine.id == id);
  }
}

/// Keeps the draft encoded, as the device does, so the encoding is tested too.
class FakeDraftStore implements SurveyDraftStore {
  String? encoded;
  int writes = 0;

  SurveyDraft? get draft =>
      encoded == null ? null : SurveyDraft.decode(encoded!);

  @override
  Future<SurveyDraft?> read() async => draft;

  @override
  Future<void> write(SurveyDraft draft) async {
    writes++;
    encoded = draft.encode();
  }

  @override
  Future<void> clear() async => encoded = null;
}

Future<List<Override>> testOverrides({
  required FakeAuth auth,
  required FakeAccount account,
  FakeOnboarding? onboarding,
  FakeDraftStore? drafts,
  FakeConsumption? consumption,
  FakeRoutines? routines,
  FakeSecureStore? store,
  DateTime Function()? clock,
  Map<String, Object> initialPreferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPreferences);
  final preferences = await SharedPreferences.getInstance();
  return [
    appConfigProvider.overrideWithValue(
      const AppConfig(
        apiBaseUrl: 'http://api.test',
        supabaseUrl: 'http://supabase.test',
        supabasePublishableKey: 'key',
      ),
    ),
    sharedPreferencesProvider.overrideWithValue(preferences),
    authRepositoryProvider.overrideWithValue(auth),
    accountRepositoryProvider.overrideWithValue(account),
    onboardingRepositoryProvider.overrideWithValue(
      onboarding ?? FakeOnboarding(),
    ),
    consumptionRepositoryProvider.overrideWithValue(
      consumption ?? FakeConsumption(),
    ),
    routineRepositoryProvider.overrideWithValue(routines ?? FakeRoutines()),
    secureStoreProvider.overrideWithValue(store ?? FakeSecureStore()),
    clockProvider.overrideWithValue(clock ?? () => DateTime(2026, 12, 21, 12)),
    surveyDraftStoreProvider.overrideWithValue(drafts ?? FakeDraftStore()),
    deviceTimezoneProvider.overrideWith((ref) async => 'Europe/Istanbul'),
    availableTimezonesProvider.overrideWith(
      (ref) async => ['Europe/Istanbul', 'UTC'],
    ),
  ];
}

ProviderScope testApp(List<Override> overrides) => ProviderScope(
  retry: (_, _) => null,
  overrides: overrides,
  child: const CarbonLiteApp(),
);
