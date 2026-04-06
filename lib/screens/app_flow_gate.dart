import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/app_flow_controller.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';
import 'setup_wizard_screen.dart';
import 'splash_screen.dart';

class AppFlowGate extends StatefulWidget {
  const AppFlowGate({super.key});

  @override
  State<AppFlowGate> createState() => _AppFlowGateState();
}

class _AppFlowGateState extends State<AppFlowGate> {
  bool _minimumSplashPassed = false;

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      context.read<AppFlowController>().initialize();
    });
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() {
          _minimumSplashPassed = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppFlowController>();

    if (!controller.isInitialized || !_minimumSplashPassed) {
      return const SplashScreen();
    }

    if (!controller.hasSeenOnboarding) {
      return const OnboardingScreen();
    }

    if (!controller.isAuthenticated) {
      return const LoginScreen();
    }

    if (controller.needsSetup) {
      return const SetupWizardScreen();
    }

    return const HomeScreen();
  }
}
