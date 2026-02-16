import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../services/cloudinary_service.dart';

class UpdateParentPage extends StatefulWidget {
  const UpdateParentPage({super.key});

  @override
  State<UpdateParentPage> createState() => _UpdateParentPageState();
}

class _UpdateParentPageState extends State<UpdateParentPage> {
  File? _mediaFile;
  bool _isUploading = false;
  final _captionController = TextEditingController();

  String? _selectedBookingId;
  String? _selectedPetName;

  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color softPurple = const Color(0xFF6C63FF);

  final String partnerUid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> _pickMedia(ImageSource source) async {
    final XFile? file = await ImagePicker().pickImage(source: source, imageQuality: 70);
    if (file != null) setState(() => _mediaFile = File(file.path));
  }

  Future<void> _submitUpdate() async {
    if (_mediaFile == null || _selectedBookingId == null || _selectedPetName == null) {
      _showSnackBar("Select a pet and a photo first!", Colors.orangeAccent);
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Assuming CloudinaryHelper exists in your project
      String? url = await CloudinaryHelper.uploadHostelImage(_mediaFile!.path);

      if (url != null) {
        await FirebaseFirestore.instance.collection('updates').add({
          'bookingId': _selectedBookingId,
          'partnerId': partnerUid,
          'petName': _selectedPetName, // Now correctly identifies which pet in the booking
          'mediaUrl': url,
          'caption': _captionController.text.trim(),
          'timestamp': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          _showSnackBar("Moment shared with parent! 🐾", Colors.greenAccent);
          setState(() {
            _mediaFile = null;
            _captionController.clear();
            _selectedBookingId = null;
            _selectedPetName = null;
          });
        }
      }
    } catch (e) {
      _showSnackBar("Update failed: $e", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isUploading = false);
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
    return Scaffold(
      backgroundColor: midnightBg,
      body: Stack(
        children: [
          Positioned(top: -50, left: -50, child: _buildGlow(300, softPurple.withOpacity(0.1))),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildSectionLabel("CHOOSE GUEST", PhosphorIcons.userCircle()),
                  const SizedBox(height: 12),
                  _buildPetDropdown(),
                  const SizedBox(height: 30),
                  _buildSectionLabel("CAPTURE MOMENT", PhosphorIcons.camera()),
                  const SizedBox(height: 12),
                  _buildMediaPreview(),
                  const SizedBox(height: 30),
                  _buildSectionLabel("CAPTION", PhosphorIcons.chatCircleText()),
                  const SizedBox(height: 12),
                  _buildCaptionInput(),
                  const SizedBox(height: 40),
                  _isUploading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : _buildSendButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .where('partnerId', isEqualTo: partnerUid)
            .where('status', isEqualTo: 'accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 15),
              child: LinearProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Text("No active guests found", style: GoogleFonts.plusJakartaSans(color: Colors.white24)),
            );
          }

          // We create a list of items that accounts for multiple pets in one booking
          List<DropdownMenuItem<String>> dropdownItems = [];

          for (var doc in snapshot.data!.docs) {
            var data = doc.data() as Map<String, dynamic>;
            List petsList = data['pets'] ?? [];

            for (var pet in petsList) {
              String petName = pet['name'] ?? "Unknown Pet";
              // We use a combined key of docId and petName to handle selection uniquely
              dropdownItems.add(
                DropdownMenuItem(
                  value: "${doc.id}_$petName",
                  child: Text(petName, style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                ),
              );
            }
          }

          return DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              dropdownColor: midnightBg,
              iconEnabledColor: primaryBlue,
              decoration: const InputDecoration(border: InputBorder.none),
              hint: Text("Select Active Guest", style: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 14)),
              value: _selectedBookingId != null && _selectedPetName != null
                  ? "${_selectedBookingId}_$_selectedPetName"
                  : null,
              items: dropdownItems,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedBookingId = val.split('_')[0];
                    _selectedPetName = val.split('_')[1];
                  });
                }
              },
            ),
          );
        },
      ),
    );
  }

  // --- REST OF THE UI REMAINS THE SAME AS YOUR PREVIOUS CODE ---

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Live Update",
              style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
          Text("Keep parents happy with real-time moments",
              style: GoogleFonts.plusJakartaSans(color: Colors.white38, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: primaryBlue.withOpacity(0.7)),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white30, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.2)),
      ],
    );
  }

  Widget _buildMediaPreview() {
    return GestureDetector(
      onTap: _showPickerOptions,
      child: Container(
        height: 280,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: _mediaFile == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(PhosphorIcons.aperture(), size: 50, color: primaryBlue.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text("Tap to capture or upload", style: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 13)),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(_mediaFile!, fit: BoxFit.cover),
              Positioned(
                top: 15, right: 15,
                child: GestureDetector(
                  onTap: () => setState(() => _mediaFile = null),
                  child: const CircleAvatar(backgroundColor: Colors.black54, child: Icon(Icons.close, color: Colors.white, size: 20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaptionInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: _captionController,
        maxLines: 2,
        style: GoogleFonts.plusJakartaSans(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Write a sweet note to the parent...",
          hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _submitUpdate,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: [primaryBlue, softPurple]),
          boxShadow: [BoxShadow(color: softPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(PhosphorIcons.paperPlaneTilt(), color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Text("SEND UPDATE", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1)),
            ],
          ),
        ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: midnightBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _pickerOption(PhosphorIcons.camera(), "Camera", ImageSource.camera),
            _pickerOption(PhosphorIcons.image(), "Gallery", ImageSource.gallery),
          ],
        ),
      ),
    );
  }

  Widget _pickerOption(IconData icon, String label, ImageSource source) {
    return GestureDetector(
      onTap: () { _pickMedia(source); Navigator.pop(context); },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.white.withOpacity(0.05), child: Icon(icon, color: primaryBlue)),
          const SizedBox(height: 10),
          Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70), child: Container(color: Colors.transparent)),
    );
  }
}