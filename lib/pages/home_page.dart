import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../data/categories.dart';
import '../models/category.dart';
import '../models/user_profile.dart';
import '../services/custom_card_store.dart';
import '../services/profile_store.dart';
import '../services/speech_service.dart';
import '../widgets/picture_card.dart';
import 'category_page.dart';
import 'settings_page.dart';
import 'welcome_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.profile, this.speaker});

  final UserProfile profile;

  /// Defaults to [SpeechService.instance]; tests pass a fake.
  final Speaker? speaker;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserProfile _profile = widget.profile;
  bool _showGreeting = true;
  Timer? _helloTimer;
  Timer? _greetingTimer;

  Speaker get _speaker => widget.speaker ?? SpeechService.instance;

  @override
  void initState() {
    super.initState();
    _helloTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) _speaker.speak('Hello ${_profile.name}');
    });
    _greetingTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _showGreeting = false);
    });
  }

  @override
  void dispose() {
    _helloTimer?.cancel();
    _greetingTimer?.cancel();
    super.dispose();
  }

  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CategoryPage(category: category, speaker: widget.speaker),
      ),
    );
  }

  Future<void> _openSettings() async {
    final updated = await Navigator.push<UserProfile>(
      context,
      MaterialPageRoute(builder: (_) => SettingsPage(profile: _profile)),
    );
    if (updated != null && mounted) {
      setState(() => _profile = updated);
    }
  }

  Future<void> _logout() async {
    await ProfileStore.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Hello ${_profile.name}'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _logout,
          ),
        ],
      ),
      body: _showGreeting
          ? Center(
              child: Lottie.asset(
                'assets/lottie/hianimation.json',
                width: 300,
                height: 300,
              ),
            )
          : ListenableBuilder(
              // Rebuild when the caregiver adds cards or photos.
              listenable: CustomCardStore.instance,
              builder: (context, _) {
                final categories =
                    CustomCardStore.instance.apply(categoriesFor(_profile));
                return PageView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return PictureCard(
                      item: category,
                      onSpeak: _speaker.speak,
                      onOpen: () => _openCategory(category),
                    );
                  },
                );
              },
            ),
    );
  }
}
