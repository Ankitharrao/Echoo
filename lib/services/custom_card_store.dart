import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';

/// A card the caregiver made with their own photo.
class CustomCard {
  const CustomCard({
    required this.id,
    required this.category,
    required this.label,
    required this.photo,
    required this.yes,
    required this.no,
  });

  final String id;

  /// Label of the category the card belongs to (e.g. "Family").
  final String category;
  final String label;

  /// File name of the photo inside the app's photo folder.
  final String photo;
  final String yes;
  final String no;

  CustomCard copyWith({String? label, String? photo, String? yes, String? no}) {
    return CustomCard(
      id: id,
      category: category,
      label: label ?? this.label,
      photo: photo ?? this.photo,
      yes: yes ?? this.yes,
      no: no ?? this.no,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'label': label,
        'photo': photo,
        'yes': yes,
        'no': no,
      };

  factory CustomCard.fromJson(Map<String, dynamic> json) => CustomCard(
        id: json['id'] as String,
        category: json['category'] as String,
        label: json['label'] as String,
        photo: json['photo'] as String,
        yes: json['yes'] as String,
        no: json['no'] as String,
      );
}

/// Everything the caregiver has customised.
class CustomCardData {
  const CustomCardData({this.photoOverrides = const {}, this.cards = const []});

  static const empty = CustomCardData();

  /// Photos that replace the picture of a built-in card, keyed by
  /// [builtInKey]. Values are photo file names.
  final Map<String, String> photoOverrides;

  final List<CustomCard> cards;

  Map<String, dynamic> toJson() => {
        'photoOverrides': photoOverrides,
        'cards': [for (final c in cards) c.toJson()],
      };

  factory CustomCardData.fromJson(Map<String, dynamic> json) => CustomCardData(
        photoOverrides: Map<String, String>.from(
            json['photoOverrides'] as Map? ?? const {}),
        cards: [
          for (final c in json['cards'] as List? ?? const [])
            CustomCard.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
      );
}

String builtInKey(String category, String label) => '$category/$label';

/// Merges the caregiver's photos and cards into [categories].
///
/// Built-in cards with a replacement photo get that photo; custom cards are
/// added at the end of their category. [resolvePhoto] turns a stored photo
/// file name into a full path.
List<Category> applyCustomCards(
  List<Category> categories,
  CustomCardData data,
  String Function(String fileName) resolvePhoto,
) {
  return [
    for (final category in categories)
      category.withItems([
        for (final item in category.items)
          if (data.photoOverrides[builtInKey(category.label, item.label)]
              case final photo?)
            item.withImage(resolvePhoto(photo))
          else
            item,
        for (final card in data.cards)
          if (card.category == category.label)
            CardItem(
              label: card.label,
              image: resolvePhoto(card.photo),
              yes: card.yes,
              no: card.no,
              customId: card.id,
            ),
      ]),
  ];
}

/// Saves caregiver photos (copied into the app's own folder, so they survive
/// even if deleted from the gallery) and the card list (in
/// shared_preferences).
class CustomCardStore extends ChangeNotifier {
  CustomCardStore({Future<Directory> Function()? baseDirectory})
      : _baseDirectory = baseDirectory ?? getApplicationDocumentsDirectory;

  static final CustomCardStore instance = CustomCardStore();

  static const _prefsKey = 'custom_cards';

  final Future<Directory> Function() _baseDirectory;
  CustomCardData _data = CustomCardData.empty;
  Directory? _photoDir;

  CustomCardData get data => _data;

  Future<void> load() async {
    final base = await _baseDirectory();
    _photoDir = Directory('${base.path}/card_photos');
    await _photoDir!.create(recursive: true);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        _data = CustomCardData.fromJson(
            Map<String, dynamic>.from(jsonDecode(raw) as Map));
      } catch (e) {
        debugPrint('Could not read custom cards: $e');
        _data = CustomCardData.empty;
      }
    }
    notifyListeners();
  }

  /// [categories] with the caregiver's photos and cards merged in.
  List<Category> apply(List<Category> categories) {
    if (_photoDir == null) return categories;
    return applyCustomCards(categories, _data, _photoPath);
  }

  String _photoPath(String fileName) => '${_photoDir!.path}/$fileName';

  bool hasPhotoOverride(String category, String label) =>
      _data.photoOverrides.containsKey(builtInKey(category, label));

  CustomCard? cardById(String id) {
    for (final card in _data.cards) {
      if (card.id == id) return card;
    }
    return null;
  }

  Future<void> addCard({
    required String category,
    required String label,
    required String sourcePhoto,
    required String yes,
    required String no,
  }) async {
    final card = CustomCard(
      id: _newId(),
      category: category,
      label: label,
      photo: await _copyPhoto(sourcePhoto),
      yes: yes,
      no: no,
    );
    await _save(CustomCardData(
      photoOverrides: _data.photoOverrides,
      cards: [..._data.cards, card],
    ));
  }

  /// Updates a card. Pass [sourcePhoto] only when the photo changed.
  Future<void> updateCard(CustomCard card, {String? sourcePhoto}) async {
    final old = cardById(card.id);
    var updated = card;
    if (sourcePhoto != null) {
      updated = card.copyWith(photo: await _copyPhoto(sourcePhoto));
      if (old != null) await _deletePhoto(old.photo);
    }
    await _save(CustomCardData(
      photoOverrides: _data.photoOverrides,
      cards: [for (final c in _data.cards) c.id == card.id ? updated : c],
    ));
  }

  Future<void> deleteCard(String id) async {
    final card = cardById(id);
    if (card == null) return;
    await _save(CustomCardData(
      photoOverrides: _data.photoOverrides,
      cards: [
        for (final c in _data.cards)
          if (c.id != id) c
      ],
    ));
    await _deletePhoto(card.photo);
  }

  /// Replaces the picture of a built-in card with the caregiver's photo.
  Future<void> setPhotoOverride(
      String category, String label, String sourcePhoto) async {
    final key = builtInKey(category, label);
    final old = _data.photoOverrides[key];
    final photo = await _copyPhoto(sourcePhoto);
    await _save(CustomCardData(
      photoOverrides: {..._data.photoOverrides, key: photo},
      cards: _data.cards,
    ));
    if (old != null) await _deletePhoto(old);
  }

  /// Goes back to the built-in picture.
  Future<void> clearPhotoOverride(String category, String label) async {
    final key = builtInKey(category, label);
    final old = _data.photoOverrides[key];
    if (old == null) return;
    await _save(CustomCardData(
      photoOverrides: {..._data.photoOverrides}..remove(key),
      cards: _data.cards,
    ));
    await _deletePhoto(old);
  }

  Future<void> _save(CustomCardData data) async {
    _data = data;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(data.toJson()));
    notifyListeners();
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<String> _copyPhoto(String sourcePath) async {
    if (_photoDir == null) await load();
    final dot = sourcePath.lastIndexOf('.');
    final extension =
        dot == -1 ? '.jpg' : sourcePath.substring(dot).toLowerCase();
    final fileName = 'photo_${_newId()}$extension';
    await File(sourcePath).copy(_photoPath(fileName));
    return fileName;
  }

  Future<void> _deletePhoto(String fileName) async {
    final file = File(_photoPath(fileName));
    if (await file.exists()) await file.delete();
  }
}
