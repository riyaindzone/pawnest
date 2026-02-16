import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class BookingRequestsPage extends StatelessWidget {
  const BookingRequestsPage({super.key});

  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color accentGreen = const Color(0xFF2EC4B6);
  final Color accentRed = const Color(0xFFFF5A5F);

  // --- DATABASE LOGIC ---
  Future<void> _updateBookingStatus(BuildContext context, String bookingId, String newStatus) async {
    final String uid = FirebaseAuth.instance.currentUser!.uid;
    try {
      await FirebaseFirestore.instance.collection('bookings').doc(bookingId).update({
        'status': newStatus,
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      });

      if (newStatus == 'accepted') {
        await FirebaseFirestore.instance.collection('partners').doc(uid).update({
          'totalBookings': FieldValue.increment(1),
        });
      }

      if (context.mounted) _showStatusSnackBar(context, newStatus);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: accentRed)
        );
      }
    }
  }

  // --- UI COMPONENTS ---
  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: midnightBg,
      appBar: AppBar(
        title: Text("Pending Requests",
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Positioned(top: -50, right: -50, child: _buildGlow(250, primaryBlue.withOpacity(0.1))),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('bookings')
                .where('partnerId', isEqualTo: uid)
                .where('status', isEqualTo: 'pending')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                physics: const BouncingScrollPhysics(),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  var doc = snapshot.data!.docs[index];
                  var data = doc.data() as Map<String, dynamic>;
                  List petsList = data['pets'] ?? [];
                  Map firstPet = petsList.isNotEmpty ? petsList[0] : {};

                  return _buildRequestCard(context, doc.id, data, firstPet, petsList.length);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(BuildContext context, String id, Map data, Map firstPet, int totalPets) {
    String start = _formatDate(data['startDate']);
    String end = _formatDate(data['endDate']);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: primaryBlue.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(PhosphorIcons.dog(), color: primaryBlue, size: 28),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        totalPets > 1 ? "${firstPet['name']} + ${totalPets - 1} more" : (firstPet['name'] ?? "Guest"),
                        style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                    Text("${firstPet['breed'] ?? 'Unknown'} • ${firstPet['gender'] ?? 'N/A'}",
                        style: GoogleFonts.plusJakartaSans(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Text("₹${data['totalPrice']}", style: GoogleFonts.plusJakartaSans(color: accentGreen, fontWeight: FontWeight.w900, fontSize: 16))
            ],
          ),
          const SizedBox(height: 20),

          // Date Summary
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(18)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _dateInfo("FROM", start),
                Icon(PhosphorIcons.arrowRight(), color: Colors.white12, size: 18),
                _dateInfo("UNTIL", end),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // --- VIEW PET DETAILS BUTTON ---
          GestureDetector(
            onTap: () => _showPetDetailsSheet(context, data['pets'] ?? []),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: primaryBlue.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(PhosphorIcons.info(), color: primaryBlue, size: 18),
                  const SizedBox(width: 8),
                  Text("VIEW PET DETAILS & CARE",
                      style: GoogleFonts.plusJakartaSans(color: primaryBlue, fontSize: 11, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          // Action Buttons
          Row(
            children: [
              Expanded(child: _actionBtn("DECLINE", accentRed.withOpacity(0.1), accentRed, () => _updateBookingStatus(context, id, 'rejected'))),
              const SizedBox(width: 15),
              Expanded(child: _actionBtn("ACCEPT", accentGreen, midnightBg, () => _updateBookingStatus(context, id, 'accepted'))),
            ],
          )
        ],
      ),
    );
  }

  // --- CARE DETAILS BOTTOM SHEET ---
  void _showPetDetailsSheet(BuildContext context, List pets) {
    showModalBottomSheet(
      context: context,
      backgroundColor: midnightBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 15),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Text("Pet Health & Instructions", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: pets.length,
                itemBuilder: (context, index) {
                  var pet = pets[index];
                  return _buildPetDetailCard(pet);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetDetailCard(Map pet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(pet['name'] ?? "Pet", style: GoogleFonts.plusJakartaSans(color: primaryBlue, fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              if (pet['isVaccinated'] == true)
                const Icon(Icons.verified, color: Colors.green, size: 20),
            ],
          ),
          const Divider(height: 25, color: Colors.white10),
          _detailRow(PhosphorIcons.warningCircle(), "Allergies", pet['allergies']),
          _detailRow(PhosphorIcons.pill(), "Medications", pet['medications']),
          _detailRow(PhosphorIcons.note(), "Instructions", pet['instructions']),
        ],
      ),
    );
  }

  // --- HELPERS ---
  Widget _detailRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white38, size: 16),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(value == null || value.isEmpty ? "None" : value, style: const TextStyle(color: Colors.white, fontSize: 13)),
            ],
          )),
        ],
      ),
    );
  }

  Widget _dateInfo(String label, String date) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.w800)),
      Text(date, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
    ],
  );

  Widget _actionBtn(String label, Color bg, Color text, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 52,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Center(child: Text(label, style: GoogleFonts.plusJakartaSans(color: text, fontWeight: FontWeight.w800, fontSize: 13))),
    ),
  );

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "N/A";
    DateTime dt = (timestamp as Timestamp).toDate();
    return DateFormat('dd MMM, yyyy').format(dt);
  }

  Widget _buildEmptyState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(PhosphorIcons.tray(), size: 80, color: Colors.white10),
    const SizedBox(height: 20),
    Text("No pending requests", style: GoogleFonts.plusJakartaSans(fontSize: 16, color: Colors.white24, fontWeight: FontWeight.w700)),
  ]));

  Widget _buildGlow(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70), child: Container(color: Colors.transparent)),
  );

  void _showStatusSnackBar(BuildContext context, String status) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Booking ${status.toUpperCase()}"),
      backgroundColor: status == 'accepted' ? accentGreen : accentRed,
      behavior: SnackBarBehavior.floating,
    ));
  }
}