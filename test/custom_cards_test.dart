import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicebloom/data/categories.dart';
import 'package:voicebloom/models/category.dart';
import 'package:voicebloom/pages/edit_card_page.dart';
import 'package:voicebloom/services/custom_card_store.dart';
import 'package:voicebloom/widgets/card_image.dart';

Category byLabel(List<Category> categories, String label) =>
    categories.firstWhere((c) => c.label == label);

void main() {
  group('Category sentence pattern', () {
    test('suggests sentences for new cards', () {
      final family = byLabel(allCategories, 'Family');
      expect(family.yesFor('Aunty'), 'I want to be with my Aunty');
      expect(family.noFor('Aunty'), "I don't want to be with my Aunty");

      final urgency = byLabel(allCategories, 'Urgency');
      expect(urgency.yesFor('Headache'), 'I have Headache');
    });
  });

  group('applyCustomCards', () {
    String resolve(String file) => '/photos/$file';

    test('returns the same cards when nothing is customised', () {
      final result =
          applyCustomCards(allCategories, CustomCardData.empty, resolve);
      for (var i = 0; i < allCategories.length; i++) {
        expect(result[i].items.length, allCategories[i].items.length);
      }
    });

    test('replaces the picture of a built-in card', () {
      final result = applyCustomCards(
        allCategories,
        CustomCardData(photoOverrides: {
          builtInKey('Family', 'Mother'): 'mum.jpg',
        }),
        resolve,
      );
      final family = byLabel(result, 'Family');
      final mother = family.items.firstWhere((i) => i.label == 'Mother');
      expect(mother.image, '/photos/mum.jpg');
      expect(mother.isAsset, isFalse);
      expect(mother.yes, 'I want to be with my Mother');
      expect(mother.isCustom, isFalse);

      final father = family.items.firstWhere((i) => i.label == 'Father');
      expect(father.isAsset, isTrue);
    });

    test('adds custom cards to the end of their category only', () {
      const card = CustomCard(
        id: '1',
        category: 'Food',
        label: 'Dosa',
        photo: 'dosa.jpg',
        yes: 'I want Dosa',
        no: "I don't want Dosa",
      );
      final result = applyCustomCards(
          allCategories, const CustomCardData(cards: [card]), resolve);

      final food = byLabel(result, 'Food');
      final original = byLabel(allCategories, 'Food');
      expect(food.items, hasLength(original.items.length + 1));
      expect(food.items.last.label, 'Dosa');
      expect(food.items.last.image, '/photos/dosa.jpg');
      expect(food.items.last.customId, '1');

      final places = byLabel(result, 'Places');
      expect(places.items.any((i) => i.label == 'Dosa'), isFalse);
    });
  });

  group('CustomCardStore', () {
    late Directory dir;
    late File source;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      dir = await Directory.systemTemp.createTemp('voicebloom_test');
      source = File('${dir.path}/picked.jpg')..writeAsBytesSync([1, 2, 3]);
    });

    tearDown(() => dir.delete(recursive: true));

    CustomCardStore newStore() =>
        CustomCardStore(baseDirectory: () async => dir);
    List<File> photos() => Directory('${dir.path}/card_photos')
        .listSync()
        .whereType<File>()
        .toList();

    test('adds a card, copies the photo and remembers it', () async {
      final store = newStore();
      await store.load();
      await store.addCard(
        category: 'Food',
        label: 'Dosa',
        sourcePhoto: source.path,
        yes: 'I want Dosa',
        no: "I don't want Dosa",
      );

      expect(photos(), hasLength(1));

      // A fresh store (like after restarting the app) sees the card.
      final reloaded = newStore();
      await reloaded.load();
      final food = byLabel(reloaded.apply(allCategories), 'Food');
      expect(food.items.last.label, 'Dosa');
      expect(File(food.items.last.image).existsSync(), isTrue);
    });

    test('changing and deleting a card cleans up old photos', () async {
      final store = newStore();
      await store.load();
      await store.addCard(
        category: 'Food',
        label: 'Dosa',
        sourcePhoto: source.path,
        yes: 'y',
        no: 'n',
      );
      final card = store.data.cards.single;

      await store.updateCard(card.copyWith(label: 'Masala dosa'),
          sourcePhoto: source.path);
      expect(photos(), hasLength(1));
      expect(store.data.cards.single.label, 'Masala dosa');
      expect(store.data.cards.single.photo, isNot(card.photo));

      await store.deleteCard(card.id);
      expect(store.data.cards, isEmpty);
      expect(photos(), isEmpty);
    });

    test('replaces and restores a built-in picture', () async {
      final store = newStore();
      await store.load();

      await store.setPhotoOverride('Family', 'Mother', source.path);
      expect(store.hasPhotoOverride('Family', 'Mother'), isTrue);
      await store.setPhotoOverride('Family', 'Mother', source.path);
      expect(photos(), hasLength(1), reason: 'old photo should be removed');

      await store.clearPhotoOverride('Family', 'Mother');
      expect(store.hasPhotoOverride('Family', 'Mother'), isFalse);
      expect(photos(), isEmpty);
      final mother = byLabel(store.apply(allCategories), 'Family')
          .items
          .firstWhere((i) => i.label == 'Mother');
      expect(mother.isAsset, isTrue);
    });

    test('ignores corrupt saved data instead of crashing', () async {
      SharedPreferences.setMockInitialValues({'custom_cards': '{not json'});
      final store = newStore();
      await store.load();
      expect(store.data.cards, isEmpty);
    });
  });

  group('CardImage', () {
    testWidgets('uses a file for caregiver photos', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: CardImage(CardItem(
            label: 'Dosa', image: '/photos/dosa.jpg', yes: 'y', no: 'n')),
      ));
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<FileImage>());
    });
  });

  group('EditCardPage', () {
    final family = byLabel(allCategories, 'Family');

    testWidgets('fills in sentences from the name', (tester) async {
      await tester
          .pumpWidget(MaterialApp(home: EditCardPage(category: family)));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Name on the card'), 'Aunty');

      expect(find.text('I want to be with my Aunty'), findsOneWidget);
      expect(find.text("I don't want to be with my Aunty"), findsOneWidget);
    });

    testWidgets('stops filling in a sentence once it is edited',
        (tester) async {
      await tester
          .pumpWidget(MaterialApp(home: EditCardPage(category: family)));
      final name = find.widgetWithText(TextFormField, 'Name on the card');

      await tester.enterText(name, 'Aunty');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Yes'), 'I love Aunty');
      await tester.enterText(name, 'Aunty Priya');

      expect(find.text('I love Aunty'), findsOneWidget);
      expect(
          find.text("I don't want to be with my Aunty Priya"), findsOneWidget);
    });

    testWidgets('asks for a photo and a name before saving', (tester) async {
      await tester
          .pumpWidget(MaterialApp(home: EditCardPage(category: family)));

      await tester.scrollUntilVisible(find.text('Add card'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Add card'));
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Add a photo'), -200,
          scrollable: find.byType(Scrollable).first);

      expect(find.text('Add a photo'), findsOneWidget);
      expect(find.text('Enter a name for the card'), findsOneWidget);
    });
  });
}
