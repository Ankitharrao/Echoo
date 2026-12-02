import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';
import '../services/speech_service.dart';
import '../widgets/profile_form.dart';
import 'manage_cards_page.dart';

/// Caregiver settings: voice (language, speed, pitch) and the child's profile.
///
/// Voice changes are saved as soon as they're made. Saving the profile closes
/// the page and returns the updated [UserProfile].
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _speech = SpeechService.instance;
  late SpeechSettings _settings = _speech.settings;

  @override
  void initState() {
    super.initState();
    // Make sure we show the saved values, even if nothing has been spoken yet.
    _speech.init().then((_) {
      if (mounted) setState(() => _settings = _speech.settings);
    });
  }

  Future<void> _saveVoice(SpeechSettings settings) async {
    setState(() => _settings = settings);
    await _speech.updateSettings(settings);
  }

  Future<void> _changeLanguage(String? code) async {
    if (code == null) return;
    await _saveVoice(_settings.copyWith(language: code));
    final available = await _speech.isLanguageAvailable(code);
    if (!available && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
          "This voice isn't installed on the device. Install it in the "
          "phone's text-to-speech settings.",
        ),
      ));
    }
  }

  Future<void> _saveProfile(UserProfile profile) async {
    await ProfileStore.save(profile);
    if (mounted) Navigator.pop(context, profile);
  }

  static String _speedName(double rate) {
    if (rate < 0.4) return 'Slow';
    if (rate > 0.6) return 'Fast';
    return 'Normal';
  }

  @override
  Widget build(BuildContext context) {
    final headingStyle = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Voice', style: headingStyle),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _settings.language,
            decoration: const InputDecoration(
              labelText: 'Language',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final language in supportedLanguages)
                DropdownMenuItem(
                  value: language.code,
                  child: Text(language.name),
                ),
            ],
            onChanged: _changeLanguage,
          ),
          const SizedBox(height: 4),
          const Text(
            'Card words are in English. Other languages read the English '
            'words with that accent.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          Text('Speaking speed: ${_speedName(_settings.rate)}'),
          Slider(
            value: _settings.rate,
            min: 0.2,
            max: 0.8,
            divisions: 6,
            label: _speedName(_settings.rate),
            onChanged: (v) =>
                setState(() => _settings = _settings.copyWith(rate: v)),
            onChangeEnd: (v) => _saveVoice(_settings.copyWith(rate: v)),
          ),
          Text('Voice pitch: ${_settings.pitch.toStringAsFixed(1)}'),
          Slider(
            value: _settings.pitch,
            min: 0.5,
            max: 1.5,
            divisions: 10,
            label: _settings.pitch.toStringAsFixed(1),
            onChanged: (v) =>
                setState(() => _settings = _settings.copyWith(pitch: v)),
            onChangeEnd: (v) => _saveVoice(_settings.copyWith(pitch: v)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.volume_up),
              label: const Text('Test voice'),
              onPressed: () => _speech.speak('Hello ${widget.profile.name}'),
            ),
          ),
          const Divider(height: 48),
          Text('Picture cards', style: headingStyle),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.add_a_photo, color: Colors.blueAccent),
            title: const Text('Photo cards'),
            subtitle: const Text(
                'Add your own photos and cards, or replace pictures'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ManageCardsPage(profile: widget.profile),
              ),
            ),
          ),
          const Divider(height: 48),
          Text('Child profile', style: headingStyle),
          const SizedBox(height: 16),
          ProfileForm(
            initial: widget.profile,
            submitLabel: 'Save profile',
            onSubmit: _saveProfile,
          ),
        ],
      ),
    );
  }
}
