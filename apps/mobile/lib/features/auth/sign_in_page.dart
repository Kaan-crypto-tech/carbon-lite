import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  AppFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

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

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    await _run(
      () => ref
          .read(authRepositoryProvider)
          .signIn(email: _email.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authRepositoryProvider);
    return AuthPage(
      title: l10n.signIn,
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.email),
                validator: (v) =>
                    looksLikeEmail(v ?? '') ? null : l10n.emailInvalid,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l10n.password,
                  suffixIcon: IconButton(
                    tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
                    icon: Icon(
                      _hidden ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
                validator: (v) =>
                    (v ?? '').isEmpty ? l10n.passwordRequired : null,
                onFieldSubmitted: (_) => _signIn(),
              ),
              if (_failure != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(_failure!),
                if (_failure!.kind == FailureKind.emailNotConfirmed)
                  TextButton(
                    onPressed: () => context.go(
                      '/verify?email=${Uri.encodeQueryComponent(_email.text.trim())}',
                    ),
                    child: Text(l10n.enterCode),
                  ),
              ],
              const SizedBox(height: 24),
              BusyButton(label: l10n.signIn, busy: _busy, onPressed: _signIn),
              if (auth.googleAvailable) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run(auth.signInWithGoogle),
                  icon: const Icon(Icons.account_circle_outlined),
                  label: Text(l10n.signInWithGoogle),
                ),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/age'),
                child: Text(l10n.noAccount),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
