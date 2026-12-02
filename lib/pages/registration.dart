import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_store.dart';
import '../utils/routes.dart';
import '../widgets/profile_form.dart';

class Registration extends StatefulWidget {
  const Registration({super.key});

  @override
  State<Registration> createState() => _RegistrationState();
}

class _RegistrationState extends State<Registration> {
  String _name = '';

  Future<void> _start(UserProfile profile) async {
    await ProfileStore.save(profile);
    if (!mounted) return;
    Navigator.pushNamed(context, MyRoutes.homeRoute, arguments: profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7F2FF), // Soft pastel blue background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(
                Icons.record_voice_over,
                size: 90,
                color: Colors.blueAccent,
              ),
              const SizedBox(height: 10),
              Text(
                'Registration Form',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent.shade700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Welcome $_name',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withValues(alpha: 0.15),
                      blurRadius: 15,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ProfileForm(
                  submitLabel: 'Start',
                  onSubmit: _start,
                  onNameChanged: (value) =>
                      setState(() => _name = value.trim()),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
