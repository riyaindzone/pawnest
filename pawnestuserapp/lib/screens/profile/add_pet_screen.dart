import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/theme.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _instrController = TextEditingController();
  final _allergyController = TextEditingController();
  final _medsController = TextEditingController();

  String _selectedGender = "Male";
  bool _isVaccinated = false;
  bool _isLoading = false;

  Future<void> _savePet() async {
    if (_nameController.text.isEmpty || _breedController.text.isEmpty) {
      _showSnackBar("Please fill in name and breed");
      return;
    }

    setState(() => _isLoading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('pets')
          .add({
        'name': _nameController.text.trim(),
        'breed': _breedController.text.trim(),
        'gender': _selectedGender,
        'instructions': _instrController.text.trim(),
        'allergies': _allergyController.text.trim(),
        'medications': _medsController.text.trim(),
        'isVaccinated': _isVaccinated,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      _showSnackBar("Error: $e");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("New Pet Profile", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Pet Name"),
            _buildTextField(_nameController, "e.g. Buddy", PhosphorIcons.dog(PhosphorIconsStyle.regular)),

            const SizedBox(height: 20),

            _buildLabel("Breed"),
            _buildTextField(_breedController, "e.g. Golden Retriever", PhosphorIcons.fingerprint(PhosphorIconsStyle.regular)),

            const SizedBox(height: 20),

            _buildLabel("Gender"),
            Row(
              children: [
                _genderOption("Male", PhosphorIcons.genderMale(PhosphorIconsStyle.bold)),
                const SizedBox(width: 15),
                _genderOption("Female", PhosphorIcons.genderFemale(PhosphorIconsStyle.bold)),
              ],
            ),

            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 20),

            _buildLabel("Health & Care Details"),
            _buildTextField(_instrController, "Special Instructions (scared of noise, etc.)", PhosphorIcons.note(PhosphorIconsStyle.regular), maxLines: 2),
            const SizedBox(height: 15),
            _buildTextField(_allergyController, "Allergies (e.g. Chicken, Gluten)", PhosphorIcons.warningCircle(PhosphorIconsStyle.regular)),
            const SizedBox(height: 15),
            _buildTextField(_medsController, "Daily Medications", PhosphorIcons.pill(PhosphorIconsStyle.regular)),

            const SizedBox(height: 15),

            CheckboxListTile(
              title: const Text("Pet is fully vaccinated", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              value: _isVaccinated,
              activeColor: AppTheme.primaryBlue,
              onChanged: (val) => setState(() => _isVaccinated = val!),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: _isLoading ? null : _savePet,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("CREATE PROFILE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // Same helper widgets as your original code...
  Widget _genderOption(String title, IconData icon) {
    bool isSelected = _selectedGender == title;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isSelected ? AppTheme.primaryBlue : Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? AppTheme.primaryBlue : Colors.grey, size: 18),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: isSelected ? AppTheme.primaryBlue : Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0, left: 4),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
  );

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppTheme.primaryBlue),
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13),
        filled: true,
        fillColor: Colors.grey.shade50,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: AppTheme.primaryBlue)),
      ),
    );
  }
}