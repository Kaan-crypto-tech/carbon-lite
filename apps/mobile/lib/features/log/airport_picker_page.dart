import 'dart:async';

import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import 'log_text.dart';

/// Searches airports on the server. Pops with the choice.
class AirportPickerPage extends ConsumerStatefulWidget {
  const AirportPickerPage({super.key});

  @override
  ConsumerState<AirportPickerPage> createState() => _AirportPickerPageState();
}

class _AirportPickerPageState extends ConsumerState<AirportPickerPage> {
  static const _minimumLength = 2;
  static const _pause = Duration(milliseconds: 300);

  Timer? _timer;
  String _query = '';

  /// Null before the first search and while one runs.
  List<api.Airport>? _airports;
  AppFailure? _failure;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _changed(String text) {
    _timer?.cancel();
    setState(() {
      _query = text.trim();
      _airports = null;
      _failure = null;
    });
    // Wait until the typing pauses instead of asking for every letter.
    if (_query.length >= _minimumLength) _timer = Timer(_pause, _search);
  }

  Future<void> _search() async {
    final query = _query;
    setState(() => _failure = null);
    try {
      final airports = await ref
          .read(consumptionRepositoryProvider)
          .searchAirports(query);
      // An answer to an earlier text must not replace a newer one.
      if (mounted && query == _query) setState(() => _airports = airports);
    } on AppFailure catch (failure) {
      if (mounted && query == _query) setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final airports = _airports;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.flightChooseAirport)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              autofocus: true,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: l10n.flightSearch,
                helperText: l10n.flightSearchHelp,
                helperMaxLines: 4,
                counterText: '',
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: _changed,
            ),
            const SizedBox(height: 16),
            if (_failure != null) ...[
              ErrorBanner(_failure!),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: _search, child: Text(l10n.retry)),
            ] else if (_query.length >= _minimumLength && airports == null)
              const Center(child: CircularProgressIndicator())
            else if (airports != null && airports.isEmpty)
              Text(l10n.flightNoAirport),
            for (final airport in airports ?? <api.Airport>[])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(airportText(airport)),
                subtitle: Text(
                  [
                    airport.name,
                    ?airport.region,
                    airport.countryCode,
                  ].join(' · '),
                ),
                onTap: () => Navigator.pop(context, airport),
              ),
          ],
        ),
      ),
    );
  }
}
