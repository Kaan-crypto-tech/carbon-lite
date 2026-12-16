import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';

/// Three independent permissions, all off by default (REQ-PRIV-001, 006).
/// Using the app never depends on any of them.
class ConsentsPage extends ConsumerStatefulWidget {
  const ConsentsPage({super.key});

  @override
  ConsumerState<ConsentsPage> createState() => _ConsentsPageState();
}

class _ConsentsPageState extends ConsumerState<ConsentsPage> {
  List<api.ConsentResponse>? _items;
  AppFailure? _failure;
  bool _busy = false;

  api.Language get _language =>
      ref.read(profileControllerProvider).value?.profile.language ??
      api.Language.en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await ref
          .read(accountRepositoryProvider)
          .listConsents(_language);
      if (mounted) setState(() => _items = items);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  Future<void> _change(api.ConsentResponse item, {required bool on}) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(accountRepositoryProvider);
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      if (on) {
        final document = item.availableDocument!;
        final accepted = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(_purposeTitle(l10n, item.purpose)),
            content: SingleChildScrollView(child: Text(document.body)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.consentAllow),
              ),
            ],
          ),
        );
        if (accepted != true) return;
        await repository.grantConsent(item.purpose, document.id, _language);
      } else {
        await repository.withdrawConsent(item.purpose, _language);
      }
      await _load();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
      // A newer document may have been published meanwhile.
      if (failure.kind == FailureKind.conflict) await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _purposeTitle(AppLocalizations l10n, api.ConsentPurpose purpose) =>
      switch (purpose) {
        api.ConsentPurpose.research => l10n.consentResearch,
        api.ConsentPurpose.sharedTraining => l10n.consentSharedTraining,
        api.ConsentPurpose.telemetry => l10n.consentTelemetry,
      };

  String _purposeBody(AppLocalizations l10n, api.ConsentPurpose purpose) =>
      switch (purpose) {
        api.ConsentPurpose.research => l10n.consentResearchBody,
        api.ConsentPurpose.sharedTraining => l10n.consentSharedTrainingBody,
        api.ConsentPurpose.telemetry => l10n.consentTelemetryBody,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = _items;
    return AuthPage(
      title: l10n.consentsTitle,
      children: [
        Text(l10n.consentsIntro),
        const SizedBox(height: 16),
        if (_failure != null) ...[
          ErrorBanner(_failure!),
          const SizedBox(height: 12),
        ],
        if (items == null && _failure == null)
          const Center(child: CircularProgressIndicator()),
        if (items == null && _failure != null)
          FilledButton(onPressed: _load, child: Text(l10n.retry)),
        for (final item in items ?? const <api.ConsentResponse>[])
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_purposeTitle(l10n, item.purpose)),
            subtitle: Text(
              item.availableDocument == null && !item.granted
                  ? '${_purposeBody(l10n, item.purpose)}\n${l10n.consentUnavailable}'
                  : _purposeBody(l10n, item.purpose),
            ),
            value: item.granted,
            // Without a published document there is nothing to agree to.
            onChanged:
                _busy || (!item.granted && item.availableDocument == null)
                ? null
                : (on) => _change(item, on: on),
          ),
      ],
    );
  }
}
