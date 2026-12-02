import 'user_profile.dart';

/// One picture card the child can tap, with the sentences spoken by the
/// Yes and No buttons.
class CardItem {
  const CardItem({
    required this.label,
    required this.image,
    required this.yes,
    required this.no,
  });

  final String label;
  final String image;
  final String yes;
  final String no;
}

/// A group of cards shown on the home screen (Food, Places, ...).
///
/// The category itself is also a [CardItem] on the home screen, so it has its
/// own label, image and Yes/No sentences.
class Category extends CardItem {
  const Category({
    required super.label,
    required super.image,
    required super.yes,
    required super.no,
    required this.title,
    required this.items,
    this.isVisibleFor,
  });

  /// Title shown in the app bar of the category's page.
  final String title;

  final List<CardItem> items;

  /// Optional rule that hides the category for some children.
  final bool Function(UserProfile profile)? isVisibleFor;

  bool visibleFor(UserProfile profile) => isVisibleFor?.call(profile) ?? true;
}
