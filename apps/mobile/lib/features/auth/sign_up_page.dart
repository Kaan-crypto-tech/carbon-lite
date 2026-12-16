import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import 'auth_widgets.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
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

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final email = _email.text.trim();
    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(email: email, password: _password.text);
      if (mounted) {
        context.go('/verify?email=${Uri.encodeQueryComponent(email)}');
      }
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthPage(
      title: l10n.createAccount,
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
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: l10n.password,
                  helperText: l10n.passwordHelp,
                  suffixIcon: IconButton(
                    tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
                    icon: Icon(
                      _hidden ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
                validator: (v) =>
                    (v ?? '').length >= 8 ? null : l10n.errorWeakPassword,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.signUpPrivacyNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_failure != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(_failure!),
              ],
              const SizedBox(height: 24),
              BusyButton(
                label: l10n.createAccount,
                busy: _busy,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/sign-in'),
                child: Text(l10n.haveAccount),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
