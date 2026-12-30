import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/social_logos.dart';
import '../../widgets/welearn_components.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  bool get _hasLength => _passwordController.text.length >= 8;
  bool get _hasCase =>
      _passwordController.text.contains(RegExp(r'[A-Z]')) &&
      _passwordController.text.contains(RegExp(r'[a-z]'));
  bool get _hasNumber => _passwordController.text.contains(RegExp(r'[0-9]'));
  bool get _hasSymbol =>
      _passwordController.text.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]'));

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const WeLearnLogoMark(size: 40),
              const SizedBox(height: 20),
              Text(
                'Create your account',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Your progress is saved on every device.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              Text('Email or phone', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'name@email.com',
                  prefixIcon: Icon(Icons.mail_outline, size: 19),
                ),
              ),
              const SizedBox(height: 18),
              Text('Password', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Create a strong password',
                  prefixIcon: const Icon(Icons.lock_outline, size: 19),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 19,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Password strength', style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _RuleCheck(label: '8 or more characters', ok: _hasLength),
                  _RuleCheck(label: 'Upper and lower case', ok: _hasCase),
                  _RuleCheck(label: 'A number', ok: _hasNumber),
                  _RuleCheck(label: 'A symbol', ok: _hasSymbol),
                ],
              ),
              const SizedBox(height: 24),
              WeLearnButton(
                label: 'Create account',
                onPressed: () {
                  final email = _emailController.text.trim();
                  if (email.isEmpty || !email.contains('@')) return;
                  final nameFromEmail = email.split('@').first;
                  context.read<AppState>().signIn(
                        email: email,
                        name: nameFromEmail,
                      );
                },
              ),
              const SizedBox(height: 16),
              Center(child: Text('or', style: Theme.of(context).textTheme.labelSmall)),
              const SizedBox(height: 16),
              WeLearnButton(
                label: 'Sign in with Apple',
                leading: const AppleLogo(size: 18),
                variant: WeLearnButtonVariant.outline,
                onPressed: () => context.read<AppState>().signIn(),
              ),
              const SizedBox(height: 12),
              WeLearnButton(
                label: 'Sign in with Google',
                leading: const GoogleGLogo(size: 18),
                variant: WeLearnButtonVariant.outline,
                onPressed: () async {
                  final error =
                      await context.read<AppState>().signInWithGoogle();
                  if (!context.mounted) return;
                  if (error != null && error != 'cancelled') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Google sign-in failed: $error')),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already learning with us? ',
                      style: Theme.of(context).textTheme.bodySmall),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const SignInScreen()),
                      );
                    },
                    child: Text(
                      'Sign in',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: context.wlAction,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleCheck extends StatelessWidget {
  final String label;
  final bool ok;
  const _RuleCheck({required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 155,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14,
            color: ok ? context.wlSuccess : context.wlSecondary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: ok ? context.wlSuccess : context.wlSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
