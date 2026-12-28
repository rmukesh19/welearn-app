import 'package:flutter/material.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const _slides = [
    _SlideData(
      bg: WeLearnColors.cobalt,
      titleColor: Colors.white,
      bodyColor: Color(0xFFE0E5FF),
      title: 'A path built\naround your goal',
      body: 'Tell us where you want to get to. We line up short lessons that take you there.',
      cta: 'Next',
      lightLogo: true,
      whiteCta: true,
    ),
    _SlideData(
      bg: WeLearnColors.sun,
      titleColor: WeLearnColors.night,
      bodyColor: Color(0xFF3A3420),
      title: 'Keep learning\nwithout signal',
      body: 'Download lessons on Wi-Fi and pick up on the train, on a plane or in a basement.',
      cta: 'Next',
      lightLogo: false,
      whiteCta: false,
    ),
    _SlideData(
      bg: WeLearnColors.lilac,
      titleColor: WeLearnColors.night,
      bodyColor: Color(0xFF302B52),
      title: 'Certificates\npeople can check',
      body: 'Every certificate has its own link, so an employer can confirm it in seconds.',
      cta: 'Create my account',
      lightLogo: false,
      whiteCta: false,
    ),
  ];

  void _openSignIn() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SignUpScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      color: slide.bg,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    WeLearnLogoMark(
                      size: 32,
                      monochromeLight: slide.lightLogo,
                      monochromeDark: !slide.lightLogo,
                    ),
                    TextButton(
                      onPressed: _openSignIn,
                      child: Text(
                        'Sign in',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: slide.titleColor,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, index) {
                    final s = _slides[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Spacer(),
                          Center(child: OnboardingArt(index: index)),
                          const Spacer(),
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
                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(_slides.length, (i) {
                        final active = i == _page;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          height: 6,
                          width: active ? 22 : 6,
                          decoration: BoxDecoration(
                            color: active
                                ? slide.titleColor
                                : slide.titleColor.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              slide.whiteCta ? Colors.white : WeLearnColors.night,
                          foregroundColor:
                              slide.whiteCta ? WeLearnColors.night : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(WeLearnRadii.control),
                          ),
                        ),
                        child: Text(
                          slide.cta,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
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
