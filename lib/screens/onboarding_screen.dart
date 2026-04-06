import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../controllers/app_flow_controller.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _current = 0;

  final List<_Page> _pages = const [
    _Page(
      title: 'CONNECT',
      desc: 'Connect all your smart home devices easily',
      titleColor: Color(0xFF6B79EA),
      bgColor: Color(0xFFECEBFF),
      icon: Icons.hub_outlined,
    ),
    _Page(
      title: 'CONTROL',
      desc: 'Control devices from anywhere',
      titleColor: Color(0xFFE86BC0),
      bgColor: Color(0xFFFFE8F6),
      icon: Icons.tune_rounded,
    ),
    _Page(
      title: 'SAVE',
      desc: 'Create scenes and automate your home',
      titleColor: Color(0xFF5E60CE),
      bgColor: Color(0xFFE9ECFF),
      icon: Icons.bolt_rounded,
    ),
  ];

  Future<void> _finishOnboarding() async {
    await context.read<AppFlowController>().completeOnboarding();
  }

  void _next() {
    if (_current == _pages.length - 1) {
      _finishOnboarding();
      return;
    }
    _ctrl.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_current];
    final isLast = _current == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  const SizedBox(width: 56),
                  const Spacer(),
                  Text(
                    'Welcome',
                    style: TextStyle(
                      color: page.titleColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _current = i),
                itemBuilder: (_, i) => _PageContent(page: _pages[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: _current == i ? 24 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: _current == i
                        ? page.titleColor
                        : const Color(0xFFD7D7D7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GradientButton(
                text: isLast ? 'Get Started' : 'Next',
                onPressed: _next,
                height: 54,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _Page {
  final String title;
  final String desc;
  final Color titleColor;
  final Color bgColor;
  final IconData icon;

  const _Page({
    required this.title,
    required this.desc,
    required this.titleColor,
    required this.bgColor,
    required this.icon,
  });
}

class _PageContent extends StatelessWidget {
  final _Page page;

  const _PageContent({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
      child: Column(
        children: [
          Image.asset(
            'assets/logo.png',
            height: 56,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.home_outlined,
              size: 56,
              color: page.titleColor,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Center(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  color: page.bgColor,
                  borderRadius: BorderRadius.circular(64),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 22,
                      right: 26,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: page.titleColor.withValues(alpha: 0.24),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 34,
                      left: 24,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.pink.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Container(
                      width: 168,
                      height: 168,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white,
                            page.titleColor.withValues(alpha: 0.16),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(42),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 14,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(page.icon, size: 92, color: page.titleColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            page.title,
            style: TextStyle(
              color: page.titleColor,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            page.desc,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
