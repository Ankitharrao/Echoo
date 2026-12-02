import 'package:flutter/material.dart';

import '../data/categories.dart';
import '../models/category.dart';
import '../models/user_profile.dart';
import '../services/custom_card_store.dart';
import '../widgets/card_image.dart';
import 'edit_card_page.dart';

/// Lists the categories so the caregiver can pick one to customise.
class ManageCardsPage extends StatelessWidget {
  const ManageCardsPage({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final store = CustomCardStore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo cards'),
        backgroundColor: Colors.blue,
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final categories = store.apply(categoriesFor(profile));
          return ListView(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Add photos of real people, places and things your child '
                  'knows, or replace a picture with your own photo.',
                  style: TextStyle(color: Colors.black54),
                ),
              ),
              for (final category in categories)
                ListTile(
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: CardImage(category, fit: BoxFit.cover),
                  ),
                  title: Text(category.title),
                  subtitle: Text(_summary(category, store)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryCardsPage(
                        categoryLabel: category.label,
                        profile: profile,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static String _summary(Category category, CustomCardStore store) {
    final own = category.items
        .where((i) =>
            i.isCustom || store.hasPhotoOverride(category.label, i.label))
        .length;
    final cards = '${category.items.length} cards';
    return own == 0 ? cards : '$cards · $own with your photos';
  }
}

/// The cards of one category, where the caregiver can add cards and change
/// photos.
class CategoryCardsPage extends StatelessWidget {
  const CategoryCardsPage({
    super.key,
    required this.categoryLabel,
    required this.profile,
  });

  final String categoryLabel;
  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final store = CustomCardStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final category = store
            .apply(allCategories)
            .firstWhere((c) => c.label == categoryLabel);

        return Scaffold(
          appBar: AppBar(
            title: Text(category.title),
            backgroundColor: Colors.blue,
          ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add_a_photo),
            label: const Text('Add card'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditCardPage(category: category),
              ),
            ),
          ),
          body: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: category.items.length,
            itemBuilder: (context, index) {
              final item = category.items[index];
              final ownPhoto = item.isCustom ||
                  store.hasPhotoOverride(category.label, item.label);
              return _CardTile(
                item: item,
                badge: item.isCustom
                    ? 'My card'
                    : ownPhoto
                        ? 'My photo'
                        : null,
                onTap: () => item.isCustom
                    ? _editCustom(context, category, item)
                    : _editBuiltIn(context, category, item, ownPhoto),
              );
            },
          ),
        );
      },
    );
  }

  void _editCustom(BuildContext context, Category category, CardItem item) {
    final card = CustomCardStore.instance.cardById(item.customId!);
    if (card == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditCardPage(
          category: category,
          existing: card,
          existingImage: item.image,
        ),
      ),
    );
  }

  Future<void> _editBuiltIn(
    BuildContext context,
    Category category,
    CardItem item,
    bool hasOwnPhoto,
  ) async {
    final store = CustomCardStore.instance;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(item.label,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.add_a_photo),
              title: const Text('Use my own photo'),
              onTap: () => Navigator.pop(context, 'photo'),
            ),
            if (hasOwnPhoto)
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Go back to the original picture'),
                onTap: () => Navigator.pop(context, 'reset'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;

    if (action == 'photo') {
      final photo = await pickCardPhoto(context);
      if (photo != null) {
        await store.setPhotoOverride(category.label, item.label, photo);
      }
    } else if (action == 'reset') {
      await store.clearPhotoOverride(category.label, item.label);
    }
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.item, required this.onTap, this.badge});

  final CardItem item;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CardImage(item),
                  ),
                  if (badge != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
