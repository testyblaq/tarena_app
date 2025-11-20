import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({Key? key}) : super(key: key);

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _gameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  File? _imageFile;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newMatch = {
        'game': _gameController.text.trim(),
        'amount': _amountController.text.trim(),
        'type': _typeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'image': _imageFile?.path,
      };
      Navigator.pop(context, newMatch);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Match")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _gameController,
                decoration: const InputDecoration(labelText: "Game"),
                validator: (v) => v!.isEmpty ? "Enter game name" : null,
              ),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Amount (₦)"),
                validator: (v) => v!.isEmpty ? "Enter amount" : null,
              ),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: "Match Type (1v1, 2v2, etc.)"),
                validator: (v) => v!.isEmpty ? "Enter match type" : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text("Upload Image"),
                    onPressed: _pickImage,
                  ),
                  const SizedBox(width: 10),
                  _imageFile != null
                      ? SizedBox(width: 50, height: 50, child: Image.file(_imageFile!, fit: BoxFit.cover))
                      : const Text("No image"),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("Create Match"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
