import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../models/category.dart';

/// A full-screen picture card: big image, big label, and Yes / No buttons.
///
/// - Tapping the picture or label speaks the label.
/// - Yes / No speak [CardItem.yes] / [CardItem.no].
/// - If [onOpen] is set, swiping up opens the card (used for categories on the
///   home screen). Screen-reader users get an "Open" action instead.
///
/// The layout adapts to the space available: in landscape the picture sits
/// beside the label and buttons, and the picture shrinks to fit small screens.
class PictureCard extends StatelessWidget {
  const PictureCard({
    super.key,
    required this.item,
    required this.onSpeak,
    this.onOpen,
  });

  final CardItem item;
  final ValueChanged<String> onSpeak;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: onOpen == null
          ? null
          : (details) {
              if ((details.primaryVelocity ?? 0) < 0) onOpen!();
            },
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              final controls = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _label(),
                  const SizedBox(height: 24),
                  _answerButtons(),
                ],
              );

              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 3, child: _picture()),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: SingleChildScrollView(child: controls),
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  Expanded(child: _picture()),
                  const SizedBox(height: 16),
                  controls,
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _picture() {
    return Semantics(
      button: true,
      label: item.label,
      hint: 'Says ${item.label}',
      customSemanticsActions: onOpen == null
          ? null
          : {CustomSemanticsAction(label: 'Open ${item.label}'): onOpen!},
      child: GestureDetector(
        onTap: () => onSpeak(item.label),
        child: Center(
          child: Image.asset(
            item.image,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }

  Widget _label() {
    // The picture already announces the label to screen readers.
    return ExcludeSemantics(
      child: GestureDetector(
        onTap: () => onSpeak(item.label),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.label,
            style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _answerButtons() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 32,
      runSpacing: 16,
      children: [
        _answerButton(
          text: 'Yes',
          sentence: item.yes,
          icon: Icons.check,
          color: Colors.green.shade700,
        ),
        _answerButton(
          text: 'No',
          sentence: item.no,
          icon: Icons.do_not_disturb_alt_outlined,
          color: Colors.red.shade700,
        ),
      ],
    );
  }

  Widget _answerButton({
    required String text,
    required String sentence,
    required IconData icon,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: () => onSpeak(sentence),
      icon: Icon(icon, size: 36),
      label: Text(
        text,
        semanticsLabel: '$text: $sentence',
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(140, 64),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
      ),
    );
  }
}
