import 'package:shared_preferences/shared_preferences.dart';

class OnboardingProgress {
  static const _key = 'onboarding_done';

  Future<bool> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_key) ?? false;
  }

  Future<void> complete() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_key, true)) {
      throw StateError('Falha ao salvar a preferência de boas-vindas.');
    }
  }
}
