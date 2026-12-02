import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category.dart';

/// Shows a card's picture, whether it's a bundled image or a caregiver photo.
class CardImage extends StatelessWidget {
  const CardImage(this.item, {super.key, this.fit = BoxFit.contain});

  final CardItem item;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (item.isAsset) {
      return Image.asset(item.image, fit: fit, excludeFromSemantics: true);
    }
    return Image.file(
      File(item.image),
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.broken_image_outlined, size: 64, color: Colors.grey),
      ),
    );
  }
}

/// Asks whether to use the camera or the gallery, then lets the caregiver
/// pick a photo. Returns the picked file's path, or `null` if cancelled.
Future<String?> pickCardPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  try {
    final photo = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    return photo?.path;
  } on PlatformException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          source == ImageSource.camera
              ? 'Could not open the camera. Check that Echoo is allowed to '
                  'use it in the phone settings.'
              : 'Could not open the gallery (${e.message ?? e.code}).',
        ),
      ));
    }
    return null;
  }
}
