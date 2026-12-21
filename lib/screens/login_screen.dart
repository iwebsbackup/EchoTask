import 'package:material_ui/material_ui.dart';

import 'package:firebase_auth/firebase_auth.dart';

import '../data/employees.dart';
import '../services/auth_service.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String _errorText = '';
  bool _obscure = true;
  bool _loading = false;
  bool _error = false;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (_user.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() {
        _error = true;
        _errorText = 'Enter username and password.';
      });
      return;
    }
    setState(() {
      _error = false;
      _loading = true;
    });
    try {
      await AuthService.signIn(_user.text, _pass.text);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
        _errorText = '${e.code}: ${e.message}';
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(R.full),
      borderSide: const BorderSide(color: C.outlineVariant),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: T.bodyMd.copyWith(color: C.onSurfaceVariant),
      filled: true,
      fillColor: C.surfaceLowest,
      isDense: true,
      prefixIcon: Icon(icon, size: 20, color: C.onSurfaceVariant),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      contentPadding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
      border: b,
      enabledBorder: b,
      focusedBorder: b.copyWith(
        borderSide: const BorderSide(color: C.primary, width: 1.5),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: Text(t, style: T.labelMd),
  );

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: C.surface,
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                24 + mq.padding.top,
                16,
                24 + mq.padding.bottom,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [
                      const SizedBox(height: 24),
                      // Brand header
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          Row(
                            spacing: 12,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(R.lg),
                                  border: Border.all(color: C.outlineVariant),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(R.lg - 1),
                                  child: Image.asset(
                                    Assets.logo,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('EchoDesk', style: T.titleLg),
                                  Text(
                                    'VOICE WORKSPACE',
                                    style: T.monoSm.copyWith(
                                      color: C.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Text('Welcome back', style: T.displayLgMobile),
                              Text(
                                'Sign in with your company credentials to access assigned voice tasks and team delegations.',
                                style: T.bodyMd.copyWith(
                                  color: C.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (_error) _errorAlert(),
                      // Form
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              _label('Username'),
                              TextField(
                                controller: _user,
                                style: T.bodyMd,
                                cursorColor: C.primary,
                                autofillHints: const [AutofillHints.username],
                                textInputAction: TextInputAction.next,
                                decoration: _decoration(
                                  hint: 'e.g. abhishek',
                                  icon: Icons.person_outline,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              _label('Password'),
                              TextField(
                                controller: _pass,
                                obscureText: _obscure,
                                style: T.bodyMd,
                                cursorColor: C.primary,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => _submit(),
                                decoration: _decoration(
                                  hint: 'Enter your password',
                                  icon: Icons.lock_outline,
                                  suffix: IconButton(
                                    tooltip: _obscure
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: C.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          EchoButton(
                            'Sign In',
                            radius: R.full,
                            onTap: _submit,
                            leading: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: C.onPrimary,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Text(
                      'EchoDesk By Proximatix Technology',
                      style: T.monoSm.copyWith(color: C.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorAlert() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.errorContainer,
        borderRadius: BorderRadius.circular(R.xl),
        border: Border.all(color: C.error),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Icon(Icons.error_outline, size: 20, color: C.onErrorContainer),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  'Sign in failed',
                  style: T.labelMd.copyWith(color: C.onErrorContainer),
                ),
                Text(
                  _errorText,
                  style: T.bodySm.copyWith(color: C.onErrorContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
