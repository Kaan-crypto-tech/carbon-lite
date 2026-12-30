import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/device_settings.dart';
import '../../app/failure_text.dart';
import '../../core/api/patches.dart';
import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_actions.dart';
import '../log/pending_queue.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  AppFailure? _failure;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await action();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setTheme(api.Theme theme) => _run(() async {
    await ref
        .read(profileControllerProvider.notifier)
        .savePreferences(
          (rev) =>
              PreferencesPatch(expectedRevision: rev, themeValue: Patch(theme)),
        );
    await ref.read(deviceSettingsProvider.notifier).setTheme(theme);
  });

  Future<void> _setLanguage(api.Language language) => _run(() async {
    await ref
        .read(profileControllerProvider.notifier)
        .saveProfile(
          (rev) => ProfilePatch(
            expectedRevision: rev,
            languageValue: Patch(language),
          ),
        );
    await ref.read(deviceSettingsProvider.notifier).setLanguage(language);
  });

  Future<void> _savePrefs(PreferencesPatch Function(int revision) build) =>
      _run(
        () =>
            ref.read(profileControllerProvider.notifier).savePreferences(build),
      );

  Future<void> _pickTime(api.PreferencesResponse prefs) async {
    final parts = (prefs.reminderTime ?? '19:00:00').split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );
    if (picked == null) return;
    final text =
        '${picked.hour.toString().padLeft(2, '0')}:'
        '${picked.minute.toString().padLeft(2, '0')}:00';
    await _savePrefs(
      (rev) => PreferencesPatch(
        expectedRevision: rev,
        reminderTimeValue: Patch(text),
      ),
    );
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final waiting = ref.read(pendingQueueProvider).value?.length ?? 0;
    if (waiting > 0) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.signOut),
          content: Text(l10n.pendingSignOut(waiting)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.signOut),
            ),
          ],
        ),
      );
      if (sure != true) return;
    }
    await _run(() => signOutAndClear(ref));
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTitle),
        content: Text(l10n.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      await ref.read(accountRepositoryProvider).deleteAccount();
      await signOutAndClear(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(profileControllerProvider);
    final email = ref.watch(sessionProvider).value?.email;
    return SafeArea(
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorBannerPadding(
                error is AppFailure ? error : AppFailure.unknown,
              ),
              FilledButton(
                onPressed: () =>
                    ref.read(profileControllerProvider.notifier).reload(),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (data) {
          if (data == null) return const SizedBox.shrink();
          final prefs = data.preferences;
          final language = data.profile.language ?? api.Language.en;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.tabProfile,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              if (email != null) Text(email, style: theme.textTheme.bodyMedium),
              if (_failure != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(_failure!),
              ],
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.editProfile),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/profile/edit'),
              ),
              ListTile(
                leading: const Icon(Icons.checklist_outlined),
                title: Text(l10n.habitsUpdate),
                subtitle: Text(l10n.habitsUpdateBody),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/profile/habits'),
              ),
              const Divider(),
              _Section(l10n.settingsAppearance),
              SegmentedButton<api.Theme>(
                segments: [
                  ButtonSegment(
                    value: api.Theme.system,
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: api.Theme.light,
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: api.Theme.dark,
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {prefs.theme},
                onSelectionChanged: _busy ? null : (s) => _setTheme(s.first),
              ),
              _Section(l10n.fieldLanguage),
              SegmentedButton<api.Language>(
                segments: [
                  ButtonSegment(
                    value: api.Language.tr,
                    label: Text(l10n.languageTr),
                  ),
                  ButtonSegment(
                    value: api.Language.en,
                    label: Text(l10n.languageEn),
                  ),
                ],
                selected: {language},
                onSelectionChanged: _busy ? null : (s) => _setLanguage(s.first),
              ),
              _Section(l10n.settingsReminders),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reminderWeekly),
                subtitle: Text(l10n.reminderNote),
                value: prefs.reminderEnabled,
                onChanged: _busy
                    ? null
                    : (on) => _savePrefs(
                        (rev) => PreferencesPatch(
                          expectedRevision: rev,
                          reminderEnabledValue: Patch(on),
                        ),
                      ),
              ),
              if (prefs.reminderEnabled) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderDay),
                  trailing: DropdownButton<int>(
                    value: prefs.reminderWeekday,
                    hint: Text(l10n.reminderDefault),
                    items: [
                      for (var day = 1; day <= 7; day++)
                        DropdownMenuItem(
                          value: day,
                          // 1 January 2024 was a Monday, so day 1 = Monday.
                          child: Text(
                            DateFormat.EEEE(
                              Localizations.localeOf(context).toString(),
                            ).format(DateTime(2024, 1, day)),
                          ),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (day) => _savePrefs(
                            (rev) => PreferencesPatch(
                              expectedRevision: rev,
                              reminderWeekdayValue: Patch(day),
                            ),
                          ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderTime),
                  trailing: TextButton(
                    onPressed: _busy ? null : () => _pickTime(prefs),
                    child: Text(
                      prefs.reminderTime?.substring(0, 5) ??
                          l10n.reminderDefault,
                    ),
                  ),
                ),
              ],
              const Divider(),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.consentsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/profile/consents'),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(l10n.signOut),
                onTap: _busy ? null : _signOut,
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  l10n.deleteTitle,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: _busy ? null : _deleteAccount,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}

class ErrorBannerPadding extends StatelessWidget {
  const ErrorBannerPadding(this.failure, {super.key});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.all(16), child: ErrorBanner(failure));
}
