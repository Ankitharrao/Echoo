import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:voicebloom/data/categories.dart';
import 'package:voicebloom/models/category.dart';
import 'package:voicebloom/models/user_profile.dart';

void main() {
  final allCards = <CardItem>[
    for (final category in allCategories) ...[category, ...category.items],
  ];

  group('card data', () {
    test('every image file exists', () {
      for (final card in allCards) {
        expect(File(card.image).existsSync(), isTrue,
            reason: '${card.label}: missing ${card.image}');
      }
    });

    test('image paths have no spaces or brackets', () {
      for (final card in allCards) {
        expect(card.image, isNot(matches(RegExp(r'[ ()]'))),
            reason: card.label);
      }
    });

    test('every card has a label and both sentences', () {
      for (final card in allCards) {
        expect(card.label.trim(), isNotEmpty);
        expect(card.yes.trim(), isNotEmpty, reason: card.label);
        expect(card.no.trim(), isNotEmpty, reason: card.label);
        expect(card.yes, isNot(card.no), reason: card.label);
        expect(card.yes, isNot(contains('  ')), reason: card.label);
        expect(card.no, isNot(contains('  ')), reason: card.label);
      }
    });

    test('every category has cards and a unique label', () {
      final labels = allCategories.map((c) => c.label).toList();
      expect(labels.toSet(), hasLength(labels.length));
      for (final category in allCategories) {
        expect(category.items, isNotEmpty, reason: category.label);
      }
    });

    test('negative sentences are really negative', () {
      final urgency = allCategories.firstWhere((c) => c.label == 'Urgency');
      final hungry = urgency.items.firstWhere((c) => c.label == 'Hungry');
      expect(hungry.yes, 'I am hungry');
      expect(hungry.no, 'I am not hungry');
    });

    test('pattern-built sentences use the label', () {
      final places = allCategories.firstWhere((c) => c.label == 'Places');
      final school = places.items.firstWhere((c) => c.label == 'School');
      expect(school.yes, 'I want to go to School');
      expect(school.no, "I don't want to go to School");
    });
  });

  group('Periods category', () {
    bool hasPeriods(int age, String gender) =>
        categoriesFor(UserProfile(name: 'A', age: age, gender: gender))
            .any((c) => c.label == 'Periods');

    test('shown for girls older than 10', () {
      expect(hasPeriods(11, 'female'), isTrue);
      expect(hasPeriods(16, 'Female'), isTrue);
    });

    test('hidden for younger girls and for boys', () {
      expect(hasPeriods(10, 'female'), isFalse);
      expect(hasPeriods(6, 'female'), isFalse);
      expect(hasPeriods(15, 'male'), isFalse);
    });

    test('all other categories are always shown', () {
      final boy = categoriesFor(
          const UserProfile(name: 'A', age: 5, gender: 'male'));
      expect(boy, hasLength(allCategories.length - 1));
    });
  });
}
