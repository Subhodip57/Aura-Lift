import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/workout_models.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile _profile = UserProfile();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await StorageService.loadUserProfile();
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  void _saveProfile() {
    StorageService.saveUserProfile(_profile);
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _profile.imagePath = image.path);
      _saveProfile();
    }
  }

  double? _calculateBMI() {
    double? h = double.tryParse(_profile.heightCm);
    double? w = double.tryParse(_profile.weightKg);
    if (h != null && w != null && h > 0 && w > 0) {
      double heightMeters = h / 100;
      return w / (heightMeters * heightMeters);
    }
    return null;
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return "Underweight • Time to bulk up!";
    if (bmi < 25) return "Normal • Great job, keep it up!";
    if (bmi < 30) return "Overweight • Time to cut down!";
    return "Obese • Focus on rigorous health tracking!";
  }

  Color _getBMIColor(double bmi, BuildContext context) {
    if (bmi < 18.5) return Colors.blueAccent;
    if (bmi < 25) return Colors.greenAccent.shade700;
    if (bmi < 30) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final double? bmi = _calculateBMI();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("PROFILE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 32, letterSpacing: 1.2)),
              ),
              const SizedBox(height: 32),
              
              // Avatar
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  backgroundImage: _profile.imagePath.isNotEmpty ? FileImage(File(_profile.imagePath)) : null,
                  child: _profile.imagePath.isEmpty 
                      ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 32),

              // Inputs Matrix
              _buildInputCard("Name", _profile.name, TextInputType.name, (v) => _profile.name = v),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildInputCard("Age", _profile.age, TextInputType.number, (v) => _profile.age = v)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputCard("Height (cm)", _profile.heightCm, TextInputType.number, (v) => _profile.heightCm = v)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInputCard("Weight (kg)", _profile.weightKg, TextInputType.number, (v) => _profile.weightKg = v)),
                ],
              ),
              
              const SizedBox(height: 48),

              // BMI Dashboard
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text("YOUR BMI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey, letterSpacing: 1.5)),
                    const SizedBox(height: 16),
                    Text(
                      bmi != null ? bmi.toStringAsFixed(1) : "--",
                      style: TextStyle(
                        fontSize: 64, 
                        fontWeight: FontWeight.w900, 
                        color: bmi != null ? _getBMIColor(bmi, context) : null
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      bmi != null ? _getBMICategory(bmi) : "Enter height and weight to view analysis",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard(String label, String value, TextInputType type, Function(String) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
          TextFormField(
            initialValue: value,
            keyboardType: type,
            onChanged: (v) {
              onChanged(v);
              setState(() {}); // Update BMI live
              _saveProfile();
            },
            decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
