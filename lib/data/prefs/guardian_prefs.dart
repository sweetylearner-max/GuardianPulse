import 'package:shared_preferences/shared_preferences.dart';

class GuardianPrefs {
  static GuardianPrefs? _instance;
  late SharedPreferences _prefs;

  GuardianPrefs._();

  static GuardianPrefs get instance => _instance!;

  static Future<void> init() async {
    _instance = GuardianPrefs._();
    _instance!._prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const _keyIsActive       = 'is_active';
  static const _keySafeWord       = 'safe_word';
  static const _keyFallThreshold  = 'fall_threshold';
  static const _keyPanicThreshold = 'panic_threshold';

  bool   get isActive       => _prefs.getBool(_keyIsActive)       ?? false;
  String get safeWord       => _prefs.getString(_keySafeWord)     ?? 'help me';
  double get fallThreshold  => _prefs.getDouble(_keyFallThreshold)  ?? 22.0;
  double get panicThreshold => _prefs.getDouble(_keyPanicThreshold) ?? 18.0;

  Future<void> setActive(bool value)           => _prefs.setBool(_keyIsActive, value);
  Future<void> setSafeWord(String value)       => _prefs.setString(_keySafeWord, value);
  Future<void> setFallThreshold(double value)  => _prefs.setDouble(_keyFallThreshold, value);
  Future<void> setPanicThreshold(double value) => _prefs.setDouble(_keyPanicThreshold, value);
}
