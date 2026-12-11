import 'package:e_commerce_elect/src/core/shopping/catalog_selections.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Cash {
  static late SharedPreferences _preferences;

  static final selections = CatalogSelections(
    (key) => _preferences.getString(key),
    (key, value) => _preferences.setString(key, value),
  );

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static bool get welcomed => _preferences.getBool("circuit.welcomed") ?? false;
  static Future<void> finishWelcome() async {
    if (!await _preferences.setBool("circuit.welcomed", true)) {
      throw StateError("Could not save welcome preference");
    }
  }

  static String? get token =>
      _preferences.getStringList('session')?.first ??
      _preferences.getString('token');

  static String? get nationalId =>
      _preferences.getStringList('session')?.last ??
      _preferences.getString('esraa');

  static String requireNationalId() {
    final id = nationalId;
    if (id == null || id.isEmpty) {
      throw StateError('Please sign in first.');
    }
    return id;
  }

  static Future<void> clearSession() async {
    for (final key in ['token', 'esraa', 'session']) {
      if (_preferences.containsKey(key) && !await _preferences.remove(key)) {
        throw StateError('Could not clear the session.');
      }
    }
  }

  static Future<void> saveSession(String token, String nationalId) async {
    final saved = await _preferences.setStringList('session', [
      token,
      nationalId,
    ]);
    if (!saved) throw StateError('Could not save the session.');
  }
}
