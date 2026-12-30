import 'package:carbonlite_api/api.dart' as api;

/// The server's limits (docs/API.md). It checks them again.
const editWindowDays = 7;
const maximumGrams = 10000;
const maximumPortions = 50;

/// Larger amounts are allowed but confirmed first, in case of a typing error.
const _unusualGrams = 1500;
const _unusualPortions = 5;

/// Whether a day is still open to corrections. The server decides in the end;
/// this only keeps a form from offering what it would refuse.
bool isEditable(DateTime day, DateTime today) =>
    today.difference(day).inDays <= editWindowDays;

/// The calendar date of a moment, as midnight UTC.
DateTime dayOf(DateTime moment) =>
    DateTime.utc(moment.year, moment.month, moment.day);

/// Null unless the text is a positive number with at most two decimals, within
/// the limit. Both decimal separators are accepted.
double? parseAmount(String text, api.FoodUnit unit) {
  final normalized = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,5}(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final value = double.parse(normalized);
  return value > 0 && value <= maximumAmount(unit) ? value : null;
}

int maximumAmount(api.FoodUnit unit) =>
    unit == api.FoodUnit.portion ? maximumPortions : maximumGrams;

bool isUnusual(double amount, api.FoodUnit unit) =>
    amount > (unit == api.FoodUnit.portion ? _unusualPortions : _unusualGrams);

const _folded = {
  'İ': 'i',
  'I': 'i',
  'ı': 'i',
  'Ş': 's',
  'ş': 's',
  'Ğ': 'g',
  'ğ': 'g',
  'Ü': 'u',
  'ü': 'u',
  'Ö': 'o',
  'ö': 'o',
  'Ç': 'c',
  'ç': 'c',
};

/// Ignores case and Turkish letters, so "istavrit" and "ISTAVRIT" find
/// "İstavrit".
String foldForSearch(String text) =>
    text.split('').map((c) => _folded[c] ?? c).join().toLowerCase().trim();

/// Groups with only the foods whose name in either language has the text.
List<api.FoodGroup> searchFoods(List<api.FoodGroup> groups, String query) {
  final wanted = foldForSearch(query);
  if (wanted.isEmpty) return groups;
  bool matches(api.LocalizedName name) =>
      foldForSearch(name.tr).contains(wanted) ||
      foldForSearch(name.en).contains(wanted);
  return [
    for (final group in groups)
      if (matches(group.name))
        group
      else if (group.foods.any((food) => matches(food.name)))
        api.FoodGroup(
          key: group.key,
          name: group.name,
          foods: [
            for (final food in group.foods)
              if (matches(food.name)) food,
          ],
        ),
  ];
}

/// Kilometres for a trip: above 0, up to 5000, at most two decimals.
const maximumDistanceKm = 5000;

double? parseDistance(String text) {
  final normalized = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,4}(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final value = double.parse(normalized);
  return value > 0 && value <= maximumDistanceKm ? value : null;
}

/// The same ranges as the onboarding survey and the server.
({double min, double max}) consumptionRange(api.ConsumptionUnit unit) =>
    unit == api.ConsumptionUnit.kWhPer100km
    ? (min: 5, max: 60)
    : (min: 1, max: 40);

double? parseConsumption(String text, api.ConsumptionUnit unit) {
  final normalized = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,2}(\.\d{1,2})?$').hasMatch(normalized)) return null;
  final value = double.parse(normalized);
  final range = consumptionRange(unit);
  return value >= range.min && value <= range.max ? value : null;
}

/// The car the user described in the onboarding survey, to start a new car
/// trip with. Unknown answers stay empty.
({String? fuel, double? consumption, int? occupants}) surveyCar(
  api.SurveyResponse? response,
) {
  String? fuel;
  double? litres;
  double? kwh;
  int? occupants;
  for (final answer in response?.answers ?? <api.Answer>[]) {
    switch (answer.questionKey) {
      case 'car.fuel':
        fuel = answer.choice;
      case 'car.consumption_litres':
        litres = answer.number?.toDouble();
      case 'car.consumption_kwh':
        kwh = answer.number?.toDouble();
      case 'car.occupancy':
        occupants = answer.number?.round();
    }
  }
  return (
    fuel: fuel,
    consumption: fuel == 'electric' ? kwh : litres,
    occupants: occupants,
  );
}
