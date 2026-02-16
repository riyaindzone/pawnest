import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../services/cloudinary_service.dart';

class EditFacilityPage extends StatefulWidget {
  const EditFacilityPage({super.key});

  @override
  State<EditFacilityPage> createState() => _EditFacilityPageState();
}

class _EditFacilityPageState extends State<EditFacilityPage> {
  final _priceController = TextEditingController();
  final _capacityController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _profileImageUrl;
  File? _imageFile;
  bool _isLoading = true;
  bool _isSaving = false;

  final String uid = FirebaseAuth.instance.currentUser!.uid;

  // Theme Colors
  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color softPurple = const Color(0xFF6C63FF);

  @override
  void initState() {
    super.initState();
    _loadFacilityData();
  }

  Future<void> _loadFacilityData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('partners').doc(uid).get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _priceController.text = data['basePrice']?.toString() ?? "";
          _capacityController.text = data['maxCapacity']?.toString() ?? "";
          _descriptionController.text = data['description'] ?? "";
          _profileImageUrl = data['profilePic'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("Error loading profile", Colors.redAccent);
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);
    try {
      String? uploadedUrl = _profileImageUrl;
      if (_imageFile != null) {
        uploadedUrl = await CloudinaryHelper.uploadHostelImage(_imageFile!.path);
      }

      await FirebaseFirestore.instance.collection('partners').doc(uid).update({
        'basePrice': double.tryParse(_priceController.text) ?? 0.0,
        'maxCapacity': int.tryParse(_capacityController.text) ?? 0,
        'description': _descriptionController.text,
        'profilePic': uploadedUrl,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      _showSnackBar("Facility updated successfully! ✨", Colors.greenAccent);
    } catch (e) {
      _showSnackBar("Update failed: $e", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
        backgroundColor: color.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return Scaffold(backgroundColor: midnightBg, body: const Center(child: CircularProgressIndicator(color: Colors.white)));

    return Scaffold(
      backgroundColor: midnightBg,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: _buildGlow(350, primaryBlue.withOpacity(0.12))),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 30),

                  // 1. Profile Image with Neon Ring
                  _buildProfileImage(),
                  const SizedBox(height: 40),

                  // 2. Form Fields
                  _buildSectionLabel("FINANCIALS", PhosphorIcons.coins()),
                  const SizedBox(height: 12),
                  _buildGlassField("Base Price Per Day (₹)", _priceController, TextInputType.number, PhosphorIcons.currencyInr()),

                  const SizedBox(height: 25),
                  _buildSectionLabel("CAPACITY", PhosphorIcons.usersFour()),
                  const SizedBox(height: 12),
                  _buildGlassField("Max Pets Allowed", _capacityController, TextInputType.number, PhosphorIcons.dog()),

                  const SizedBox(height: 25),
                  _buildSectionLabel("ABOUT YOUR NEST", PhosphorIcons.pencilLine()),
                  const SizedBox(height: 12),
                  _buildGlassField("Describe your facility...", _descriptionController, TextInputType.multiline, PhosphorIcons.article(), maxLines: 5),

                  const SizedBox(height: 40),

                  // 3. Save Button
                  _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : _buildActionButton("SAVE CHANGES", primaryBlue, _saveChanges),

                  const SizedBox(height: 15),

                  // 4. Logout (Styled subtle)
                  TextButton.icon(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                    },
                    icon: Icon(PhosphorIcons.signOut(), color: Colors.redAccent.withOpacity(0.7), size: 18),
                    label: Text("Sign Out Account", style: GoogleFonts.plusJakartaSans(color: Colors.redAccent.withOpacity(0.7), fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Facility Profile", style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), shape: BoxShape.circle),
            child: Icon(PhosphorIcons.gearSix(), color: Colors.white, size: 22),
          )
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    return GestureDetector(
      onTap: _pickImage,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 140, width: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primaryBlue.withOpacity(0.3), width: 2),
                boxShadow: [BoxShadow(color: primaryBlue.withOpacity(0.1), blurRadius: 30, spreadRadius: 5)],
              ),
            ),
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white.withOpacity(0.05),
              backgroundImage: _imageFile != null
                  ? FileImage(_imageFile!)
                  : (_profileImageUrl != null ? NetworkImage(_profileImageUrl!) as ImageProvider : null),
              child: (_imageFile == null && _profileImageUrl == null)
                  ? Icon(PhosphorIcons.cameraPlus(), size: 40, color: primaryBlue)
                  : null,
            ),
            Positioned(
              bottom: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: primaryBlue, shape: BoxShape.circle, border: Border.all(color: midnightBg, width: 3)),
                child: const Icon(Icons.edit, size: 16, color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white30),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white30, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      ],
    );
  }

  Widget _buildGlassField(String hint, TextEditingController controller, TextInputType type, IconData icon, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: primaryBlue.withOpacity(0.7), size: 20),
          hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [color, softPurple]),
          boxShadow: [BoxShadow(color: softPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Center(
          child: Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1)),
        ),
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container(color: Colors.transparent)),
    );
  }
}