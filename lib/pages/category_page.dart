import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/speech_service.dart';
import '../widgets/picture_card.dart';

/// Shows the cards of one category, one per screen. Swipe left/right to move
/// between cards.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.category, this.speaker});

  final Category category;

  /// Defaults to [SpeechService.instance]; tests pass a fake.
  final Speaker? speaker;

  @override
  Widget build(BuildContext context) {
    final speak = (speaker ?? SpeechService.instance).speak;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(category.title),
        backgroundColor: Colors.orange,
      ),
      body: PageView.builder(
        itemCount: category.items.length,
        itemBuilder: (context, index) =>
            PictureCard(item: category.items[index], onSpeak: speak),
      ),
    );
  }
}
