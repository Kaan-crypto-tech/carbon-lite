import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_actions.dart';
import '../auth/auth_widgets.dart';
import 'profile_form.dart';

/// First-time profile setup. The router sends signed-in users here until the
/// required profile fields are saved.
class SetupPage extends ConsumerWidget {
  const SetupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(profileControllerProvider).value;
    return AuthPage(
      title: l10n.setupTitle,
      showBack: false,
      children: [
        Text(l10n.setupBody),
        const SizedBox(height: 16),
        if (state != null)
          // The router leaves this page by itself once the profile is complete.
          ProfileForm(initial: state.profile, onSaved: () {}),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => signOutAndClear(ref),
          child: Text(l10n.signOut),
        ),
      ],
    );
  }
}
