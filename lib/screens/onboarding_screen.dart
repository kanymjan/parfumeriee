import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _currentPage = 0;

  final List<_OBData> _pages = const [
    _OBData(
      tag: 'ОТКРОЙТЕ МИР АРОМАТОВ',
      title: 'Fragrance That\nDefines You',
      subtitle:
          'Откройте для себя сотни роскошных ароматов от мировых брендов. Каждый флакон — история.',
      imageUrl:
          'https://images.unsplash.com/photo-1541643600914-78b084683702?w=600',
      gradientColors: [Color(0xFF5B21B6), Color(0xFF9333EA)],
    ),
    _OBData(
      tag: 'БЫСТРАЯ ДОСТАВКА',
      title: 'Доставим прямо\nк вашей двери',
      subtitle:
          'Оформите заказ в 3 клика. Доставляем ваши любимые ароматы за 1–2 дня по всему Казахстану.',
      imageUrl:
          'https://images.unsplash.com/photo-1616077168779-62bc45d1b1a6?w=600',
      gradientColors: [Color(0xFF7C3AED), Color(0xFFD946EF)],
    ),
    _OBData(
      tag: 'ТОЛЬКО ОРИГИНАЛЫ',
      title: 'Гарантия\nподлинности',
      subtitle:
          'Работаем только с официальными поставщиками. Каждый парфюм сертифицирован и оригинален.',
      imageUrl:
          'https://images.unsplash.com/photo-1587017539504-67cfbddac569?w=600',
      gradientColors: [Color(0xFF9333EA), Color(0xFFEC4899)],
    ),
  ];

  Future<void> _done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/main');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _OBPage(data: _pages[i]),
          ),

          // Кнопка Пропустить
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 20,
            child: TextButton(
              onPressed: _done,
              child: Text(
                'Пропустить',
                style: GoogleFonts.lato(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Нижние контролы
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SmoothPageIndicator(
                  controller: _ctrl,
                  count: _pages.length,
                  effect: ExpandingDotsEffect(
                    dotColor: Colors.white.withValues(alpha: 0.4),
                    activeDotColor: Colors.white,
                    dotHeight: 8,
                    dotWidth: 8,
                    expansionFactor: 3,
                  ),
                ),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: _currentPage == _pages.length - 1
                      ? ElevatedButton(
                          onPressed: _done,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(double.infinity, 54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: const Text('Начать покупки  →'),
                        )
                      : ElevatedButton(
                          onPressed: () => _ctrl.nextPage(
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 54),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Далее',
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OBPage extends StatelessWidget {
  final _OBData data;
  const _OBPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Фото
        Image.network(
          data.imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, prog) =>
              prog == null ? child : Container(color: data.gradientColors[0]),
          errorBuilder: (_, __, ___) =>
              Container(color: data.gradientColors[0]),
        ),
        // Градиент поверх фото
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                data.gradientColors[0].withValues(alpha: 0.85),
                data.gradientColors[1].withValues(alpha: 0.75),
                Colors.transparent,
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
        // Текст
        Positioned(
          bottom: 160,
          left: 32,
          right: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  data.tag,
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                data.title,
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                data.subtitle,
                style: GoogleFonts.lato(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OBData {
  final String tag;
  final String title;
  final String subtitle;
  final String imageUrl;
  final List<Color> gradientColors;

  const _OBData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.gradientColors,
  });
}
