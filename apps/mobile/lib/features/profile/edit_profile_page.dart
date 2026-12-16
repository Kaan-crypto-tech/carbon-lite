import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/profile_controller.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import '../onboarding/profile_form.dart';

class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(profileControllerProvider).value;
    return AuthPage(
      title: l10n.editProfile,
      children: [
        if (state != null)
          ProfileForm(initial: state.profile, onSaved: () => context.pop()),
      ],
    );
  }
}
