import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import 'onboarding_screen.dart';
import 'sign_in_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  void _goNext() {
    if (!mounted) return;
    final app = context.read<AppState>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            app.onboardingDone ? const SignInScreen() : const OnboardingScreen(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), _goNext);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WeLearnColors.night,
      body: GestureDetector(
        onTap: () {
          _timer?.cancel();
          _goNext();
        },
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.78, end: 1.0),
            duration: const Duration(milliseconds: 620),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) => Opacity(
              opacity: ((scale - 0.78) / 0.22).clamp(0.0, 1.0),
              child: Transform.scale(scale: scale, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const WeLearnLogoMark(size: 64),
                const SizedBox(height: 18),
                Text(
                  'WeLearn',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
