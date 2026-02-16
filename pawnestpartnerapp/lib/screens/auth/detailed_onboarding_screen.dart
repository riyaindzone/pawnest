import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/cloudinary_service.dart';

class DetailedOnboardingPage extends StatefulWidget {
  const DetailedOnboardingPage({super.key});

  @override
  State<DetailedOnboardingPage> createState() => _DetailedOnboardingPageState();
}

class _DetailedOnboardingPageState extends State<DetailedOnboardingPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _hostelNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _aadhaarController = TextEditingController();

  // Files
  File? _idPhoto;
  File? _hostelPhoto;
  File? _licensePhoto;
  bool _isSubmitting = false;

  // Theme Colors
  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color accentPurple = const Color(0xFF6C63FF);

  @override
  void dispose() {
    _hostelNameController.dispose();
    _addressController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  // Pick Image Logic
  Future<void> _pickImage(int type) async {
    final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70
    );
    if (picked != null) {
      setState(() {
        if (type == 1) _idPhoto = File(picked.path);
        else if (type == 2) _hostelPhoto = File(picked.path);
        else _licensePhoto = File(picked.path);
      });
    }
  }

  // Submit Logic
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() ||
        _idPhoto == null ||
        _hostelPhoto == null ||
        _licensePhoto == null) {
      _showSnackBar("Please complete all fields and 3 uploads", Colors.orange);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;

      // 1. Upload all 3 to Cloudinary
      String? idUrl = await CloudinaryHelper.uploadHostelImage(_idPhoto!.path, folder: 'id_proofs');
      String? hostelUrl = await CloudinaryHelper.uploadHostelImage(_hostelPhoto!.path, folder: 'facility_pics');
      String? licenseUrl = await CloudinaryHelper.uploadHostelImage(_licensePhoto!.path, folder: 'licenses');

      // 2. Update Firestore
      await FirebaseFirestore.instance.collection('partners').doc(uid).update({
        'hostelName': _hostelNameController.text.trim(),
        'address': _addressController.text.trim(),
        'aadhaarNumber': _aadhaarController.text.trim(),
        'idProofUrl': idUrl,
        'profilePic': hostelUrl,
        'licenseUrl': licenseUrl, // New Field
        'onboardingComplete': true,
        'isApproved': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) Navigator.pushReplacementNamed(context, '/waiting');
    } catch (e) {
      _showSnackBar("Submission failed: $e", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: midnightBg,
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(top: -100, left: -50, child: _buildGlow(400, primaryBlue.withOpacity(0.12))),
          Positioned(bottom: 100, right: -50, child: _buildGlow(300, accentPurple.withOpacity(0.08))),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 35),

                    _buildSectionLabel("BUSINESS DETAILS", Icons.info_outline_rounded),
                    const SizedBox(height: 15),
                    _buildInput(_hostelNameController, "Business/Hostel Name", Icons.storefront),
                    const SizedBox(height: 15),
                    _buildInput(_addressController, "Full Address in Mumbai", Icons.map_outlined, maxLines: 2),
                    const SizedBox(height: 15),
                    _buildInput(_aadhaarController, "Aadhaar Number", Icons.badge_outlined, isNumber: true),

                    const SizedBox(height: 35),

                    _buildSectionLabel("VERIFICATION DOCUMENTS", Icons.cloud_upload_outlined),
                    const SizedBox(height: 15),

                    // Row for ID and Facility
                    Row(
                      children: [
                        Expanded(child: _buildUploadCard("Aadhaar / ID", _idPhoto, 1)),
                        const SizedBox(width: 15),
                        Expanded(child: _buildUploadCard("Hostel Photo", _hostelPhoto, 2)),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Full width for License
                    _buildUploadCard("Business License / Certificate", _licensePhoto, 3, isWide: true),

                    const SizedBox(height: 50),

                    _isSubmitting
                        ? const Center(child: CircularProgressIndicator(color: Colors.white))
                        : _buildSubmitButton(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Sub-Widgets ---

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Step 2 of 2",
          style: GoogleFonts.plusJakartaSans(color: primaryBlue, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Text(
          "Detailed Profile",
          style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        Text(
          "Complete this to start receiving bookings",
          style: GoogleFonts.plusJakartaSans(color: Colors.white.withOpacity(0.5), fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: primaryBlue.withOpacity(0.7)),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(color: Colors.white.withOpacity(0.4), fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2),
        ),
      ],
    );
  }

  Widget _buildInput(TextEditingController controller, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w500),
        validator: (v) => v!.isEmpty ? "Field Required" : null,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: primaryBlue.withOpacity(0.7), size: 20),
          hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white.withOpacity(0.2), fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildUploadCard(String title, File? file, int type, {bool isWide = false}) {
    return GestureDetector(
      onTap: () => _pickImage(type),
      child: Container(
        height: isWide ? 130 : 160,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: file != null ? primaryBlue.withOpacity(0.4) : Colors.white.withOpacity(0.08),
            width: 1.5,
          ),
        ),
        child: file == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isWide ? Icons.assignment_outlined : Icons.add_a_photo_outlined, color: primaryBlue, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: Colors.white.withOpacity(0.4), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(file, fit: BoxFit.cover),
              Container(color: Colors.black38),
              const Center(child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 40)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return InkWell(
      onTap: _submitForm,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 65,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: [primaryBlue, accentPurple]),
          boxShadow: [
            BoxShadow(color: accentPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Center(
          child: Text(
            "SUBMIT FOR REVIEW",
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.2),
          ),
        ),
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90), child: Container(color: Colors.transparent)),
    );
  }
}