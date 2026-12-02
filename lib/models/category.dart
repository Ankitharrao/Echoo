import 'user_profile.dart';

/// One picture card the child can tap, with the sentences spoken by the
/// Yes and No buttons.
class CardItem {
  const CardItem({
    required this.label,
    required this.image,
    required this.yes,
    required this.no,
    this.customId,
  });

  final String label;

  /// Either a bundled asset (`assets/images/...`) or the absolute path of a
  /// photo the caregiver added.
  final String image;

  final String yes;
  final String no;

  /// Set for cards the caregiver created; `null` for built-in cards.
  final String? customId;

  bool get isCustom => customId != null;

  bool get isAsset => image.startsWith('assets/');

  CardItem withImage(String image) => CardItem(
        label: label,
        image: image,
        yes: yes,
        no: no,
        customId: customId,
      );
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
    this.yesPrefix = 'I want',
    this.noPrefix = "I don't want",
    this.isVisibleFor,
  });

  /// Title shown in the app bar of the category's page.
  final String title;

  final List<CardItem> items;

  /// Start of the sentences for cards in this category, e.g. "I want to go to"
  /// + label. Used to suggest sentences for new caregiver cards.
  final String yesPrefix;
  final String noPrefix;

  /// Optional rule that hides the category for some children.
  final bool Function(UserProfile profile)? isVisibleFor;

  bool visibleFor(UserProfile profile) => isVisibleFor?.call(profile) ?? true;

  String yesFor(String label) => '$yesPrefix $label';
  String noFor(String label) => '$noPrefix $label';

  Category withItems(List<CardItem> items) => Category(
        label: label,
        image: image,
        yes: yes,
        no: no,
        title: title,
        items: items,
        yesPrefix: yesPrefix,
        noPrefix: noPrefix,
        isVisibleFor: isVisibleFor,
      );
}
