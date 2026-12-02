/// Validation for the child profile form.
class Validators {
  static const minAge = 1;
  static const maxAge = 25;

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Enter the child's name";
    }
    return null;
  }

  static String? gender(String? value) {
    if (value == null || value.isEmpty) {
      return 'Choose a gender';
    }
    return null;
  }

  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Enter the child's age";
    }
    final age = int.tryParse(value.trim());
    if (age == null) {
      return 'Age must be a number';
    }
    if (age < minAge || age > maxAge) {
      return 'Enter an age between $minAge and $maxAge';
    }
    return null;
  }
}
