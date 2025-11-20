// lib/screens/create_match_screen.dart
import 'package:flutter/material.dart';

class CreateMatchScreen extends StatefulWidget {
  final Function(Map<String, dynamic>)? onMatchCreated;

  const CreateMatchScreen({Key? key, this.onMatchCreated}) : super(key: key);

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedGame;
  String? selectedType;
  final TextEditingController stakeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // Map of games and their image URLs
  final Map<String, String> gameImages = {
    'Free Fire': 'https://drive.google.com/uc?export=view&id=150xCEZ38PiK9_NBOcxcZWgG_Q9LCLTOD',
    'COD Mobile': 'https://drive.google.com/uc?export=view&id=1h46nHWliZdjgZwDgW7Il2gMCbG8_B8Uq',
    'PUBG': 'https://drive.google.com/uc?export=view&id=1Zgj7dLB2L79gCOeC--Ioyno51KYtUVk5',
    'Bloodstrike': 'https://drive.google.com/uc?export=view&id=1FYB6GCpHdEwACur4obWc9xRISOIXF33X',
  };

  final List<String> matchTypes = ['1v1', '2v2', '4v4'];

  void _createMatch() {
    if (_formKey.currentState!.validate()) {
      final newMatch = {
        'game': selectedGame!,
        'mode': selectedType!,
        'stake': int.tryParse(stakeController.text) ?? 500,
        'creator': 'You',
        'players': 1,
        'image': gameImages[selectedGame!],
      };

      // Call the callback to add match to home screen
      if (widget.onMatchCreated != null) widget.onMatchCreated!(newMatch);

      Navigator.pop(context, true); // return true for success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Match')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Game'),
                value: selectedGame,
                items: gameImages.keys
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => selectedGame = v),
                validator: (v) => v == null ? 'Please select a game' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Match Type'),
                value: selectedType,
                items: matchTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => selectedType = v),
                validator: (v) => v == null ? 'Please select match type' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: stakeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stake Amount'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter stake';
                  if (int.tryParse(v) == null) return 'Enter valid number';
                  if ((int.tryParse(v) ?? 0) < 500) return 'Minimum stake is 500';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _createMatch,
                child: const Text('Create Match'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
