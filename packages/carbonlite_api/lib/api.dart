//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library openapi.api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/catalogs_api.dart';
part 'api/consent_api.dart';
part 'api/consumption_api.dart';
part 'api/deletion_api.dart';
part 'api/footprints_api.dart';
part 'api/health_api.dart';
part 'api/onboarding_api.dart';
part 'api/profile_api.dart';
part 'api/routines_api.dart';

part 'model/activity_create.dart';
part 'model/activity_list.dart';
part 'model/activity_page.dart';
part 'model/activity_response.dart';
part 'model/activity_update.dart';
part 'model/age_band.dart';
part 'model/airport.dart';
part 'model/airport_list.dart';
part 'model/alternative.dart';
part 'model/alternative_response.dart';
part 'model/answer.dart';
part 'model/cabin_class.dart';
part 'model/calculation_method.dart';
part 'model/car_fuel.dart';
part 'model/category.dart';
part 'model/category_total.dart';
part 'model/comparison.dart';
part 'model/condition.dart';
part 'model/consent_document.dart';
part 'model/consent_grant.dart';
part 'model/consent_list_response.dart';
part 'model/consent_purpose.dart';
part 'model/consent_response.dart';
part 'model/consumption_unit.dart';
part 'model/day_footprint.dart';
part 'model/deletion_request.dart';
part 'model/deletion_response.dart';
part 'model/entry_provenance.dart';
part 'model/error_body.dart';
part 'model/error_response.dart';
part 'model/estimated_result.dart';
part 'model/factor_reference.dart';
part 'model/flight_entry.dart';
part 'model/flight_response.dart';
part 'model/food.dart';
part 'model/food_basis.dart';
part 'model/food_catalog.dart';
part 'model/food_entry.dart';
part 'model/food_entry_response.dart';
part 'model/food_group.dart';
part 'model/food_unit.dart';
part 'model/footprint_list.dart';
part 'model/language.dart';
part 'model/localized_name.dart';
part 'model/localized_text.dart';
part 'model/meal.dart';
part 'model/missing_results.dart';
part 'model/option.dart';
part 'model/preferences_response.dart';
part 'model/preferences_update.dart';
part 'model/profile_response.dart';
part 'model/profile_update.dart';
part 'model/question.dart';
part 'model/question_type.dart';
part 'model/response_submission.dart';
part 'model/result_status.dart';
part 'model/routine_create.dart';
part 'model/routine_list.dart';
part 'model/routine_response.dart';
part 'model/routine_transport.dart';
part 'model/routine_update.dart';
part 'model/section.dart';
part 'model/source_reference.dart';
part 'model/status_response.dart';
part 'model/survey_definition.dart';
part 'model/survey_response.dart';
part 'model/theme.dart';
part 'model/total_status.dart';
part 'model/transport_catalog.dart';
part 'model/transport_entry.dart';
part 'model/transport_entry_response.dart';
part 'model/transport_kind.dart';
part 'model/transport_mode.dart';
part 'model/uncomputable_reason.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
