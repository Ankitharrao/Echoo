import 'dart:io';

import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/custom_card_store.dart';
import '../services/speech_service.dart';
import '../widgets/card_image.dart';

/// Create or edit a caregiver photo card.
///
/// The Yes / No sentences are filled in from the category's pattern as the
/// label is typed (e.g. "I want to be with my" + "Aunty"), until the caregiver
/// edits them by hand.
class EditCardPage extends StatefulWidget {
  const EditCardPage({
    super.key,
    required this.category,
    this.existing,
    this.existingImage,
  });

  final Category category;

  /// The card being edited, or `null` to add a new one.
  final CustomCard? existing;

  /// Full path of [existing]'s photo.
  final String? existingImage;

  @override
  State<EditCardPage> createState() => _EditCardPageState();
}

class _EditCardPageState extends State<EditCardPage> {
  final _formKey = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _yes = TextEditingController(text: widget.existing?.yes);
  late final _no = TextEditingController(text: widget.existing?.no);

  /// Path of a newly picked photo, if any.
  String? _newPhoto;

  // Stop auto-filling a sentence once the caregiver has typed in it.
  late bool _yesEdited = widget.existing != null &&
      widget.existing!.yes != widget.category.yesFor(widget.existing!.label);
  late bool _noEdited = widget.existing != null &&
      widget.existing!.no != widget.category.noFor(widget.existing!.label);

  bool _saving = false;
  bool _photoMissing = false;

  bool get _isNew => widget.existing == null;
  String? get _photoPath => _newPhoto ?? widget.existingImage;

  @override
  void dispose() {
    _label.dispose();
    _yes.dispose();
    _no.dispose();
    super.dispose();
  }

  void _onLabelChanged(String value) {
    final label = value.trim();
    if (!_yesEdited) {
      _yes.text = label.isEmpty ? '' : widget.category.yesFor(label);
    }
    if (!_noEdited) {
      _no.text = label.isEmpty ? '' : widget.category.noFor(label);
    }
  }

  Future<void> _pickPhoto() async {
    final photo = await pickCardPhoto(context);
    if (photo != null && mounted) {
      setState(() {
        _newPhoto = photo;
        _photoMissing = false;
      });
    }
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _photoMissing = _photoPath == null);
    if (!formOk || _photoMissing) return;

    setState(() => _saving = true);
    final store = CustomCardStore.instance;
    try {
      if (_isNew) {
        await store.addCard(
          category: widget.category.label,
          label: _label.text.trim(),
          sourcePhoto: _newPhoto!,
          yes: _yes.text.trim(),
          no: _no.text.trim(),
        );
      } else {
        await store.updateCard(
          widget.existing!.copyWith(
            label: _label.text.trim(),
            yes: _yes.text.trim(),
            no: _no.text.trim(),
          ),
          sourcePhoto: _newPhoto,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save the card: $e')),
        );
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${widget.existing!.label}"?'),
        content: const Text('The card and its photo will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await CustomCardStore.instance.deleteCard(widget.existing!.id);
    if (mounted) Navigator.pop(context);
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  @override
  Widget build(BuildContext context) {
    final photo = _photoPath;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew
            ? 'New card in ${widget.category.title}'
            : 'Edit ${widget.existing!.label}'),
        backgroundColor: Colors.blue,
        actions: [
          if (!_isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete card',
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Not a ListView: it would drop off-screen fields, and the form
        // would then skip validating them.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: photo == null ? 'Add a photo' : 'Change photo',
                child: InkWell(
                  onTap: _pickPhoto,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 260,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FBFF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _photoMissing ? Colors.red : Colors.blueAccent,
                        width: _photoMissing ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: photo == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  size: 64, color: Colors.blueAccent),
                              SizedBox(height: 8),
                              Text('Tap to add a photo'),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(File(photo), fit: BoxFit.contain),
                              const Positioned(
                                right: 8,
                                bottom: 8,
                                child: Chip(
                                  avatar: Icon(Icons.edit, size: 18),
                                  label: Text('Change'),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              if (_photoMissing)
                const Padding(
                  padding: EdgeInsets.only(top: 8, left: 12),
                  child: Text('Add a photo',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _label,
                decoration: const InputDecoration(
                  labelText: 'Name on the card',
                  hintText: 'e.g. Aunty Priya',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                onChanged: _onLabelChanged,
                validator: (v) => _required(v, 'Enter a name for the card'),
              ),
              const SizedBox(height: 24),
              Text('What the buttons say',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _sentenceField(
                controller: _yes,
                label: 'Yes',
                color: Colors.green.shade700,
                onEdited: () => _yesEdited = true,
              ),
              const SizedBox(height: 16),
              _sentenceField(
                controller: _no,
                label: 'No',
                color: Colors.red.shade700,
                onEdited: () => _noEdited = true,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    _isNew ? 'Add card' : 'Save changes',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sentenceField({
    required TextEditingController controller,
    required String label,
    required Color color,
    required VoidCallback onEdited,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
        prefixIcon: Icon(
          label == 'Yes' ? Icons.check : Icons.do_not_disturb_alt_outlined,
          color: color,
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.volume_up),
          tooltip: 'Hear it',
          onPressed: () {
            if (controller.text.trim().isNotEmpty) {
              SpeechService.instance.speak(controller.text.trim());
            }
          },
        ),
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => onEdited(),
      validator: (v) => _required(v, 'Enter what the $label button says'),
    );
  }
}
