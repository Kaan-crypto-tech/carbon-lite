import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 48),
                ExcludeSemantics(
                  child: Icon(
                    Icons.eco_outlined,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.appName,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
                const SizedBox(height: 12),
                Text(l10n.welcomeTagline, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Text(l10n.welcomeHonesty, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 40),
                FilledButton(
                  onPressed: () => context.go('/age'),
                  child: Text(l10n.createAccount),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go('/sign-in'),
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
