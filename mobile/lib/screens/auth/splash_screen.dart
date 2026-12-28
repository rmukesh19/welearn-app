import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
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
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          );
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
