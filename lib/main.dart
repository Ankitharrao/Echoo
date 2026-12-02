import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/user_profile.dart';
import 'pages/home_page.dart';
import 'pages/registration.dart';
import 'pages/welcome_page.dart';
import 'services/custom_card_store.dart';
import 'services/profile_store.dart';
import 'services/speech_service.dart';
import 'utils/routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profile = await ProfileStore.load();
  await CustomCardStore.instance.load();
  // Load voice settings in the background so the first word is quick.
  unawaited(SpeechService.instance.init());
  runApp(VoiceBloomApp(initialProfile: profile));
}

class VoiceBloomApp extends StatelessWidget {
  const VoiceBloomApp({super.key, this.initialProfile});

  /// The saved profile, or `null` if the child hasn't registered yet.
  final UserProfile? initialProfile;

  @override
  Widget build(BuildContext context) {
    final profile = initialProfile;

    return MaterialApp(
      title: 'VoiceBloom',
      themeMode: ThemeMode.light,
      darkTheme: ThemeData(brightness: Brightness.dark),
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: GoogleFonts.lato().fontFamily,
      ),
      // Skip the welcome and registration screens once a profile is saved.
      home: profile != null ? HomePage(profile: profile) : const WelcomePage(),
      routes: {
        MyRoutes.loginRoute: (context) => const Registration(),
        MyRoutes.homeRoute: (context) => HomePage(
              profile:
                  ModalRoute.of(context)!.settings.arguments as UserProfile,
            ),
      },
    );
  }
}
