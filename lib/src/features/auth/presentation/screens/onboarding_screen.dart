import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:health_fit_tracker/src/core/theme/app_theme.dart';
import 'package:health_fit_tracker/src/features/auth/presentation/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  int _currentPage = 0;
  bool _isLastPage = false;

  final List<OnboardingModel> onboardingPages = [
    OnboardingModel(
      title: 'Track Your Steps',
      description: 'Monitor your daily step count and stay active throughout the day with our intuitive step tracker.',
      lottieAsset: 'assets/animations/steps_animation.json',
    ),
    OnboardingModel(
      title: 'Monitor Heart Rate',
      description: 'Keep an eye on your heart rate during workouts and daily activities for better health insights.',
      lottieAsset: 'assets/animations/heart_rate_animation.json',
    ),
    OnboardingModel(
      title: 'Sync with Google Fit',
      description: 'Connect with Google Fit to get a comprehensive view of your health and fitness data in one place.',
      lottieAsset: 'assets/animations/sync_animation.json',
    ),
    OnboardingModel(
      title: 'Bluetooth Connectivity',
      description: 'Connect with external devices via Bluetooth for real-time data tracking and analysis.',
      lottieAsset: 'assets/animations/bluetooth_animation.json',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
      _isLastPage = page == onboardingPages.length - 1;
    });
  }

  void _navigateToAuth() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _navigateToAuth,
                child: const Text('Skip'),
              ),
            ),
            
            // Page View for Onboarding Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingPages.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, index) {
                  return OnboardingPage(
                    model: onboardingPages[index],
                  );
                },
              ),
            ),
            
            // Page Indicator
            SmoothPageIndicator(
              controller: _pageController,
              count: onboardingPages.length,
              effect: WormEffect(
                dotColor: Colors.grey.shade300,
                activeDotColor: AppTheme.primaryColor,
                dotWidth: 10,
                dotHeight: 10,
                spacing: 8,
              ),
              onDotClicked: (index) => _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              ),
            ),
            
            // Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Previous Button
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 80), // Placeholder for alignment
                  
                  // Next/Get Started Button
                  ElevatedButton(
                    onPressed: () {
                      if (_isLastPage) {
                        _navigateToAuth();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(_isLastPage ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final OnboardingModel model;

  const OnboardingPage({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie Animation
          SizedBox(
            width: size.width * 0.8,
            height: size.width * 0.8,
            child: Lottie.asset(
              model.lottieAsset,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),
          // Title
          Text(
            model.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            model.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withAlpha((0.7 * 255).round()),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class OnboardingModel {
  final String title;
  final String description;
  final String lottieAsset;

  OnboardingModel({
    required this.title,
    required this.description,
    required this.lottieAsset,
  });
}
