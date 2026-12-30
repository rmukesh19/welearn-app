import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_animations.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  late final AnimationController _floatCtrl;
  double _pageOffset = 0;
  int _page = 0;

  static const _slides = [
    _SlideData(
      bg: WeLearnColors.cobalt,
      titleColor: Colors.white,
      bodyColor: Color(0xFFE0E5FF),
      title: 'A path built\naround your goal',
      body:
          'Tell us where you want to get to. We line up short lessons that take you there.',
      cta: 'Next',
      lightLogo: true,
      whiteCta: true,
    ),
    _SlideData(
      bg: WeLearnColors.sun,
      titleColor: WeLearnColors.night,
      bodyColor: Color(0xFF3A3420),
      title: 'Keep learning\nwithout signal',
      body:
          'Download lessons on Wi-Fi and pick up on the train, on a plane or in a basement.',
      cta: 'Next',
      lightLogo: false,
      whiteCta: false,
    ),
    _SlideData(
      bg: WeLearnColors.lilac,
      titleColor: WeLearnColors.night,
      bodyColor: Color(0xFF302B52),
      title: 'Certificates\npeople can check',
      body:
          'Every certificate has its own link, so an employer can confirm it in seconds.',
      cta: 'Create my account',
      lightLogo: false,
      whiteCta: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_controller.hasClients) {
        setState(() {
          _pageOffset = _controller.page ?? _page.toDouble();
        });
      }
    });
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  Color _interpolatedBg() {
    final clamped = _pageOffset.clamp(0.0, _slides.length - 1.0);
    final i = clamped.floor();
    final next = math.min(i + 1, _slides.length - 1);
    final t = clamped - i;
    return Color.lerp(_slides[i].bg, _slides[next].bg, t) ?? _slides[_page].bg;
  }

  void _openSignIn() {
    context.read<AppState>().markOnboardingDone();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.read<AppState>().markOnboardingDone();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SignUpScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];
    final bg = _interpolatedBg();

    return ColoredBox(
      color: bg,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar with animated logo & Skip/Sign in
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: WeLearnLogoMark(
                        key: ValueKey('logo-${slide.lightLogo}'),
                        size: 32,
                        monochromeLight: slide.lightLogo,
                        monochromeDark: !slide.lightLogo,
                      ),
                    ),
                    TextButton(
                      onPressed: _openSignIn,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 240),
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                              color: slide.titleColor,
                            ),
                        child: const Text('Sign in'),
                      ),
                    ),
                  ],
                ),
              ),

              // Smooth parallax PageView
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, index) {
                    final s = _slides[index];
                    final delta = index - _pageOffset; // 0 when centered
                    final absDelta = delta.abs().clamp(0.0, 1.0);
                    final artScale = 1.0 - (absDelta * 0.18);
                    final artOpacity = 1.0 - (absDelta * 0.45);
                    final artTranslateX = delta * 56;
                    final artRotate = delta * 0.08;
                    final textTranslateY = absDelta * 26;
                    final textOpacity = (1.0 - absDelta * 1.4).clamp(0.0, 1.0);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Spacer(),
                          Center(
                            child: AnimatedBuilder(
                              animation: _floatCtrl,
                              builder: (context, child) {
                                final bob =
                                    math.sin(_floatCtrl.value * math.pi) * 8;
                                return Opacity(
                                  opacity: artOpacity,
                                  child: Transform.translate(
                                    offset: Offset(artTranslateX, -bob),
                                    child: Transform.rotate(
                                      angle: artRotate,
                                      child: Transform.scale(
                                        scale: artScale,
                                        child: child,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: OnboardingArt(index: index),
                            ),
                          ),
                          const Spacer(),
                          Opacity(
                            opacity: textOpacity,
                            child: Transform.translate(
                              offset: Offset(delta * 24, textTranslateY),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displaySmall
                                        ?.copyWith(color: s.titleColor),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    s.body,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: s.bodyColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom controls: animated pill indicator + tactile CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(_slides.length, (i) {
                        final active = i == _page;
                        return GestureDetector(
                          onTap: () => _controller.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 420),
                            curve: Curves.easeOutCubic,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.only(right: 6),
                            height: 6,
                            width: active ? 28 : 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? slide.titleColor
                                  : slide.titleColor.withValues(alpha: 0.32),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    WeLearnTapScale(
                      onTap: _next,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          color: slide.whiteCta
                              ? Colors.white
                              : WeLearnColors.night,
                          borderRadius:
                              BorderRadius.circular(WeLearnRadii.control),
                        ),
                        alignment: Alignment.center,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Text(
                            slide.cta,
                            key: ValueKey('cta-${slide.cta}'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: slide.whiteCta
                                  ? WeLearnColors.night
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideData {
  final Color bg;
  final Color titleColor;
  final Color bodyColor;
  final String title;
  final String body;
  final String cta;
  final bool lightLogo;
  final bool whiteCta;

  const _SlideData({
    required this.bg,
    required this.titleColor,
    required this.bodyColor,
    required this.title,
    required this.body,
    required this.cta,
    required this.lightLogo,
    required this.whiteCta,
  });
}
