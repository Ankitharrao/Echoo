/// The child using the app, as entered on the registration form.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.age,
    required this.gender,
  });

  final String name;
  final int age;

  /// Either `"male"` or `"female"`.
  final String gender;

  bool get isFemale => gender.toLowerCase() == 'female';
}
