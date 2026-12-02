import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicebloom/models/user_profile.dart';
import 'package:voicebloom/services/profile_store.dart';
import 'package:voicebloom/utils/validators.dart';

void main() {
  group('Validators', () {
    test('name', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('Asha'), isNull);
    });

    test('gender', () {
      expect(Validators.gender(null), isNotNull);
      expect(Validators.gender(''), isNotNull);
      expect(Validators.gender('female'), isNull);
    });

    test('age', () {
      expect(Validators.age(null), isNotNull);
      expect(Validators.age(''), isNotNull);
      expect(Validators.age('abc'), 'Age must be a number');
      expect(Validators.age('0'), isNotNull);
      expect(Validators.age('26'), isNotNull);
      expect(Validators.age('1'), isNull);
      expect(Validators.age(' 12 '), isNull);
      expect(Validators.age('25'), isNull);
    });
  });

  group('ProfileStore', () {
    test('returns null when nothing is saved', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await ProfileStore.load(), isNull);
    });

    test('saves and loads a profile', () async {
      SharedPreferences.setMockInitialValues({});
      await ProfileStore.save(
          const UserProfile(name: 'Asha', age: 12, gender: 'female'));

      final profile = await ProfileStore.load();
      expect(profile?.name, 'Asha');
      expect(profile?.age, 12);
      expect(profile?.gender, 'female');
    });

    test('treats incomplete data from older versions as not registered',
        () async {
      // Older versions saved age 0 / empty gender when parsing failed.
      SharedPreferences.setMockInitialValues(
          {'name': 'Asha', 'age': 0, 'gender': ''});
      expect(await ProfileStore.load(), isNull);
    });

    test('clear removes the profile but keeps voice settings', () async {
      SharedPreferences.setMockInitialValues({
        'name': 'Asha',
        'age': 12,
        'gender': 'female',
        'isRegistered': true,
        'speech_rate': 0.3,
      });
      await ProfileStore.clear();

      expect(await ProfileStore.load(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('isRegistered'), isNull);
      expect(prefs.getDouble('speech_rate'), 0.3);
    });
  });
}
