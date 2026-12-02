import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

/// Saves the child's profile on the device.
class ProfileStore {
  static const _nameKey = 'name';
  static const _ageKey = 'age';
  static const _genderKey = 'gender';

  /// Returns the saved profile, or `null` if the child hasn't registered yet
  /// (or the saved data is incomplete).
  static Future<UserProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey);
    final age = prefs.getInt(_ageKey);
    final gender = prefs.getString(_genderKey);

    if (name == null || name.isEmpty) return null;
    if (age == null || age <= 0) return null;
    if (gender == null || gender.isEmpty) return null;

    return UserProfile(name: name, age: age, gender: gender);
  }

  static Future<void> save(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, profile.name);
    await prefs.setInt(_ageKey, profile.age);
    await prefs.setString(_genderKey, profile.gender);
  }

  /// Removes the profile. Voice settings are kept.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.remove(_ageKey);
    await prefs.remove(_genderKey);
    // Written by older versions of the app; no longer used.
    await prefs.remove('isRegistered');
  }
}
