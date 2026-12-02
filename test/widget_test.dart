import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voicebloom/data/categories.dart';
import 'package:voicebloom/models/user_profile.dart';
import 'package:voicebloom/pages/category_page.dart';
import 'package:voicebloom/pages/home_page.dart';
import 'package:voicebloom/pages/registration.dart';
import 'package:voicebloom/services/speech_service.dart';

class FakeSpeaker implements Speaker {
  final spoken = <String>[];

  @override
  Future<void> speak(String text) async => spoken.add(text);
}

/// Sets the test screen size in logical pixels.
void setScreenSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  final urgency = allCategories.firstWhere((c) => c.label == 'Urgency');

  group('CategoryPage', () {
    testWidgets('speaks the label and the Yes / No sentences', (tester) async {
      final speaker = FakeSpeaker();
      await tester.pumpWidget(MaterialApp(
        home: CategoryPage(category: urgency, speaker: speaker),
      ));

      expect(find.text('Urgent needs'), findsOneWidget);

      await tester.tap(find.text('Pee'));
      await tester.tap(find.text('Yes'));
      await tester.tap(find.text('No'));

      expect(speaker.spoken, ['Pee', 'I want to pee', "I don't want to pee"]);
    });

    testWidgets('swiping shows the next card', (tester) async {
      final speaker = FakeSpeaker();
      await tester.pumpWidget(MaterialApp(
        home: CategoryPage(category: urgency, speaker: speaker),
      ));

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Thirsty'), findsOneWidget);
    });

    // An overflow would fail these tests with a layout error.
    for (final (name, size) in [
      ('small phone', const Size(320, 568)),
      ('large phone', const Size(412, 915)),
      ('landscape phone', const Size(800, 360)),
      ('tablet', const Size(1024, 1366)),
    ]) {
      testWidgets('fits on a $name', (tester) async {
        setScreenSize(tester, size);
        await tester.pumpWidget(MaterialApp(
          home: CategoryPage(category: urgency, speaker: FakeSpeaker()),
        ));
        expect(find.text('Yes'), findsOneWidget);
        expect(find.text('No'), findsOneWidget);
      });
    }

    testWidgets('has screen reader labels', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        home: CategoryPage(category: urgency, speaker: FakeSpeaker()),
      ));

      expect(find.bySemanticsLabel('Pee'), findsOneWidget);
      expect(find.bySemanticsLabel('Yes: I want to pee'), findsOneWidget);
      expect(find.bySemanticsLabel("No: I don't want to pee"), findsOneWidget);
      semantics.dispose();
    });
  });

  group('HomePage', () {
    testWidgets('greets the child, then shows categories', (tester) async {
      final speaker = FakeSpeaker();
      await tester.pumpWidget(MaterialApp(
        home: HomePage(
          profile: const UserProfile(name: 'Asha', age: 8, gender: 'female'),
          speaker: speaker,
        ),
      ));

      expect(find.text('Hello Asha'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(speaker.spoken, ['Hello Asha']);

      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Urgency'), findsOneWidget);

      await tester.tap(find.text('Yes'));
      expect(speaker.spoken.last, 'I have Urgency');
    });

    testWidgets('swiping up opens the category', (tester) async {
      final speaker = FakeSpeaker();
      await tester.pumpWidget(MaterialApp(
        home: HomePage(
          profile: const UserProfile(name: 'Asha', age: 8, gender: 'female'),
          speaker: speaker,
        ),
      ));
      await tester.pump(const Duration(seconds: 6));

      await tester.fling(find.text('Urgency'), const Offset(0, -300), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Urgent needs'), findsOneWidget);
      expect(find.text('Pee'), findsOneWidget);
    });

    testWidgets('leaving before the greeting ends does not crash',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: HomePage(
          profile: const UserProfile(name: 'Asha', age: 8, gender: 'female'),
          speaker: FakeSpeaker(),
        ),
      ));
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    });
  });

  group('Registration', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('shows errors for an empty form', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Registration()));

      await tester.ensureVisible(find.text('Start'));
      await tester.tap(find.text('Start'));
      await tester.pump();

      expect(find.text("Enter the child's name"), findsOneWidget);
      expect(find.text('Choose a gender'), findsOneWidget);
      expect(find.text("Enter the child's age"), findsOneWidget);
    });

    testWidgets('rejects an out-of-range age', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Registration()));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Age'), '40');
      await tester.ensureVisible(find.text('Start'));
      await tester.tap(find.text('Start'));
      await tester.pump();

      expect(find.text('Enter an age between 1 and 25'), findsOneWidget);
    });

    testWidgets('age field only accepts digits', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Registration()));

      final age = find.widgetWithText(TextFormField, 'Age');
      await tester.enterText(age, '1a2');

      expect(tester.widget<TextFormField>(age).controller!.text, '12');
    });
  });
}
