import 'package:shared_preferences/shared_preferences.dart';

/// Small key-value settings that aren't part of the habit data.
class AppSettings {
  static const _onboardingKey = 'habit_garden.onboarding_complete.v1';

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
}
