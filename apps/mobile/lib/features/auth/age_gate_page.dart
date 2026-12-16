import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

/// The age band picked before sign-up. It lives only in memory and is saved
/// with the profile after the account exists.
class PendingAgeBand extends Notifier<api.AgeBand?> {
  @override
  api.AgeBand? build() => null;

  // ignore: use_setters_to_change_properties
  void set(api.AgeBand? value) => state = value;
}

final pendingAgeBandProvider = NotifierProvider<PendingAgeBand, api.AgeBand?>(
  PendingAgeBand.new,
);

enum _Choice { under13, teen, adult }

/// Asks for the age band before anything is stored. Under 13 stops here:
/// no account is created and nothing is saved (REQ-PRIV-004).
class AgeGatePage extends ConsumerStatefulWidget {
  const AgeGatePage({super.key});

  @override
  ConsumerState<AgeGatePage> createState() => _AgeGatePageState();
}

class _AgeGatePageState extends ConsumerState<AgeGatePage> {
  _Choice? _choice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthPage(
      title: l10n.ageGateTitle,
      children: [
        Text(l10n.ageGateBody),
        const SizedBox(height: 16),
        RadioGroup<_Choice>(
          groupValue: _choice,
          onChanged: (value) => setState(() => _choice = value),
          child: Column(
            children: [
              RadioListTile<_Choice>(
                value: _Choice.under13,
                title: Text(l10n.ageUnder13),
              ),
              RadioListTile<_Choice>(
                value: _Choice.teen,
                title: Text(l10n.ageBand1317),
              ),
              RadioListTile<_Choice>(
                value: _Choice.adult,
                title: Text(l10n.ageBand18Plus),
              ),
            ],
          ),
        ),
        if (_choice == _Choice.under13) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.ageBlocked,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _choice == null || _choice == _Choice.under13
              ? null
              : () {
                  ref
                      .read(pendingAgeBandProvider.notifier)
                      .set(
                        _choice == _Choice.teen
                            ? api.AgeBand.n1317
                            : api.AgeBand.n18plus,
                      );
                  context.go('/sign-up');
                },
          child: Text(l10n.continueAction),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go('/welcome'),
          child: Text(l10n.back),
        ),
      ],
    );
  }
}
