import 'package:carbonlite_api/api.dart' as api;
import 'package:country_picker/country_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/api/patches.dart';
import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/age_gate_page.dart';
import '../auth/auth_actions.dart';
import '../auth/auth_widgets.dart';
import 'timezone_providers.dart';

enum _Age { under13, teen, adult }

/// Language, country, city, time zone and age band. Used for the first setup
/// and later for editing (REQ-ACCOUNT-001).
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({required this.initial, required this.onSaved, super.key});

  final api.ProfileResponse initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late api.Language? _language = widget.initial.language;
  late String? _country = widget.initial.countryCode;
  late String? _timezone = widget.initial.timezone;
  late _Age? _age = switch (widget.initial.ageBand ??
      ref.read(pendingAgeBandProvider)) {
    api.AgeBand.n1317 => _Age.teen,
    api.AgeBand.n18plus => _Age.adult,
    _ => null,
  };
  late final TextEditingController _city = TextEditingController(
    text: widget.initial.city ?? '',
  );
  bool _busy = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  bool get _complete =>
      _language != null &&
      _country != null &&
      _timezone != null &&
      _age != null;

  Future<void> _save() async {
    if (_age == _Age.under13) {
      await _confirmUnder13();
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
    });
    final city = _city.text.trim();
    try {
      await ref
          .read(profileControllerProvider.notifier)
          .saveProfile(
            (revision) => ProfilePatch(
              expectedRevision: revision,
              languageValue: Patch(_language!),
              countryCodeValue: Patch(_country!),
              cityValue: Patch(city.isEmpty ? null : city),
              timezoneValue: Patch(_timezone!),
              ageBandValue: Patch(
                _age == _Age.teen ? api.AgeBand.n1317 : api.AgeBand.n18plus,
              ),
            ),
          );
      if (mounted) widget.onSaved();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A child under 13 may not use the app: the new account is deleted.
  Future<void> _confirmUnder13() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.under13DialogTitle),
        content: Text(l10n.under13DialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.under13DialogConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(accountRepositoryProvider).deleteAccount();
      await signOutAndClear(ref);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deviceZone = ref.watch(deviceTimezoneProvider).value;
    _timezone ??= deviceZone;
    final zones = ref.watch(availableTimezonesProvider).value ?? const [];
    final countryName = _country == null
        ? null
        : CountryLocalizations.of(context)
                  ?.countryName(countryCode: _country!) ??
              _country;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.fieldLanguage, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<api.Language>(
          emptySelectionAllowed: true,
          segments: [
            ButtonSegment(value: api.Language.tr, label: Text(l10n.languageTr)),
            ButtonSegment(value: api.Language.en, label: Text(l10n.languageEn)),
          ],
          selected: {?_language},
          onSelectionChanged: (s) =>
              setState(() => _language = s.isEmpty ? null : s.first),
        ),
        const SizedBox(height: 20),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.fieldCountry),
          subtitle: Text(countryName ?? l10n.fieldCountryHint),
          trailing: const Icon(Icons.arrow_drop_down),
          onTap: () => showCountryPicker(
            context: context,
            showPhoneCode: false,
            onSelect: (c) => setState(() => _country = c.countryCode),
          ),
        ),
        TextField(
          controller: _city,
          maxLength: 80,
          decoration: InputDecoration(labelText: l10n.fieldCity),
        ),
        const SizedBox(height: 8),
        if (zones.isEmpty)
          Text('${l10n.fieldTimezone}: ${_timezone ?? '…'}')
        else
          DropdownMenu<String>(
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.fieldTimezone),
            initialSelection: _timezone,
            enableFilter: true,
            requestFocusOnTap: true,
            dropdownMenuEntries: [
              for (final zone in zones)
                DropdownMenuEntry(value: zone, label: zone),
            ],
            onSelected: (value) => setState(() => _timezone = value),
          ),
        const SizedBox(height: 20),
        Text(l10n.fieldAgeBand, style: Theme.of(context).textTheme.titleSmall),
        RadioGroup<_Age>(
          groupValue: _age,
          onChanged: (value) => setState(() => _age = value),
          child: Column(
            children: [
              RadioListTile<_Age>(
                value: _Age.under13,
                title: Text(l10n.ageUnder13),
              ),
              RadioListTile<_Age>(
                value: _Age.teen,
                title: Text(l10n.ageBand1317),
              ),
              RadioListTile<_Age>(
                value: _Age.adult,
                title: Text(l10n.ageBand18Plus),
              ),
            ],
          ),
        ),
        if (_failure != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(_failure!),
        ],
        const SizedBox(height: 20),
        BusyButton(
          label: l10n.save,
          busy: _busy,
          // Under 13 needs nothing else: no profile is saved.
          onPressed: _complete || _age == _Age.under13 ? _save : null,
        ),
      ],
    );
  }
}
