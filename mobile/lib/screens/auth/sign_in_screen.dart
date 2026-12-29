import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/social_logos.dart';
import '../../widgets/welearn_components.dart';
import 'otp_screen.dart';
import 'reset_password_screen.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _googleLoading = false;
  bool _loginLoading = false;
  String? _emailError;
  String? _passwordError;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _googleLoading = true);
    final error = await context.read<AppState>().signInWithGoogle();
    if (!mounted) return;
    setState(() => _googleLoading = false);
    if (error != null && error != 'cancelled') {
      final isConfigError = error.contains('ApiException: 10') ||
          error.contains('sign_in_failed');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isConfigError
                ? 'Add your Android SHA-1 fingerprint in Firebase Console, then re-download google-services.json.'
                : 'Google sign-in failed: $error',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    setState(() {
      _emailError = (email.isEmpty || !email.contains('@') || !email.contains('.'))
          ? 'Check the format, like name@email.com'
          : null;
      _passwordError =
          pass.length < 6 ? 'Passwords have at least 6 characters' : null;
    });

    if (_emailError != null || _passwordError != null) return;

    setState(() => _loginLoading = true);
    final app = context.read<AppState>();
    final res = await app.api.loginStudent(email, pass);
    if (!mounted) return;
    setState(() => _loginLoading = false);

    if (res['ok'] == true) {
      final userMap = res['user'] as Map<String, dynamic>?;
      if (userMap != null) {
        app.signIn(
          email: (userMap['email'] ?? email).toString(),
          name: (userMap['name'] ?? '').toString(),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OtpScreen(email: email)),
        );
      }
    } else {
      setState(() {
        _passwordError = (res['error'] ?? 'Invalid email or password').toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;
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
                'Welcome back',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to pick up where you stopped.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              Text('Email or phone', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'name@email.com',
                  prefixIcon: const Icon(Icons.mail_outline, size: 19),
                  errorText: _emailError,
                ),
              ),
              const SizedBox(height: 18),
              Text('Password', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline, size: 19),
                  errorText: _passwordError,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 19,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
                    );
                  },
                  child: Text(
                    'Forgot password?',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: context.wlAction,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              WeLearnButton(
                label: 'Sign in',
                loading: _loginLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
              Center(
                child: Text('or', style: Theme.of(context).textTheme.labelSmall),
              ),
              const SizedBox(height: 16),
              if (isAndroid) ...[
                WeLearnButton(
                  label: 'Sign in with Google',
                  leading: const GoogleGLogo(size: 18),
                  variant: WeLearnButtonVariant.outline,
                  loading: _googleLoading,
                  onPressed: _handleGoogleSignIn,
                ),
                const SizedBox(height: 12),
                WeLearnButton(
                  label: 'Sign in with Apple',
                  leading: const AppleLogo(size: 18),
                  variant: WeLearnButtonVariant.outline,
                  onPressed: () => context.read<AppState>().signIn(),
                ),
              ] else ...[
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
                  loading: _googleLoading,
                  onPressed: _handleGoogleSignIn,
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('New to WeLearn? ', style: Theme.of(context).textTheme.bodySmall),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
                    child: Text(
                      'Create account',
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
