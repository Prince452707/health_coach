import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/services/hive_service.dart';
import 'package:health_coach/features/dashboard/dashboard_controller.dart';
import 'package:health_coach/features/dashboard/dashboard_screen.dart';
import 'package:health_coach/features/onboarding/onboarding_controller.dart';
import 'package:health_coach/features/onboarding/onboarding_screen.dart';
import 'package:health_coach/features/profile/profile_controller.dart';
import 'package:health_coach/core/services/auth_service.dart';
import 'package:health_coach/features/auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Artificial delay for splash screen
    await Future.delayed(const Duration(seconds: 2));

    try {
      // Initialize AuthService
      final authService = Get.put(AuthService());

      // Check if user is logged in
      if (authService.isLoggedIn) {
        // User is authenticated, check onboarding status
        final profile = await HiveService.getUserProfile();
        if (profile.onboardingCompleted) {
          Get.put(ProfileController());
          Get.put(DashboardController());
          Get.offAll(() => const DashboardScreen());
        } else {
          Get.offAll(
            () => const OnboardingScreen(),
            binding: BindingsBuilder(() {
              Get.put(OnboardingController());
            }),
          );
        }
      } else {
        // User not authenticated, go to login
        Get.offAll(() => const LoginScreen());
      }
    } catch (e) {
      // Fallback to login if something goes wrong
      Get.offAll(() => const LoginScreen());
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.amber, Colors.orange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.fitness_center, size: 100, color: Colors.white),
              SizedBox(height: 20),
              Text(
                'AI Fitness Coach',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
