import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// The phone's own time zone, as an IANA name such as "Europe/Istanbul".
final deviceTimezoneProvider = FutureProvider<String>(
  (ref) async => (await FlutterTimezone.getLocalTimezone()).identifier,
);

final availableTimezonesProvider = FutureProvider<List<String>>((ref) async {
  final zones = await FlutterTimezone.getAvailableTimezones();
  return [for (final zone in zones) zone.identifier]..sort();
});
