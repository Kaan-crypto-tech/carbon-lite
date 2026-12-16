import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

/// Confirms the e-mail address with the 6-digit code. On success the session
/// starts and the router moves on by itself.
class VerifyCodePage extends ConsumerStatefulWidget {
  const VerifyCodePage({required this.email, super.key});

  final String email;

  @override
  ConsumerState<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends ConsumerState<VerifyCodePage> {
  final _code = TextEditingController();
  bool _busy = false;
  bool _resent = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != 6) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifySignUpCode(email: widget.email, code: _code.text);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _failure = null;
      _resent = false;
    });
    try {
      await ref.read(authRepositoryProvider).resendSignUpCode(widget.email);
      if (mounted) setState(() => _resent = true);
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthPage(
      title: l10n.verifyTitle,
      children: [
        Text(l10n.verifyBody(widget.email)),
        const SizedBox(height: 16),
        TextField(
          controller: _code,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.verifyCodeLabel),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _verify(),
        ),
        if (_failure != null) ...[
          const SizedBox(height: 8),
          ErrorBanner(_failure!),
        ],
        if (_resent) ...[
          const SizedBox(height: 8),
          Semantics(liveRegion: true, child: Text(l10n.verifyResent)),
        ],
        const SizedBox(height: 16),
        BusyButton(
          label: l10n.verifyAction,
          busy: _busy,
          onPressed: _code.text.length == 6 ? _verify : null,
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: _resend, child: Text(l10n.verifyResend)),
        TextButton(
          onPressed: () => context.go('/sign-in'),
          child: Text(l10n.backToSignIn),
        ),
      ],
    );
  }
}
