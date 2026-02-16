import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color accentAmber = const Color(0xFFFFB627);

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: midnightBg,
      appBar: AppBar(
        title: Text("Parent Reviews",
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
          // Ambient Glow
          Positioned(top: -50, left: -50, child: _buildGlow(250, primaryBlue.withOpacity(0.1))),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('reviews')
                .where('partnerId', isEqualTo: uid)
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildEmptyState();
              }

              final reviews = snapshot.data!.docs;

              double sum = 0;
              for (var doc in reviews) {
                sum += (doc['rating'] as num).toDouble();
              }
              double average = sum / reviews.length;

              return Column(
                children: [
                  _buildRatingHeader(average, reviews.length),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Row(
                      children: [
                        Text("Recent Feedback",
                            style: GoogleFonts.plusJakartaSans(
                                color: Colors.white.withOpacity(0.5),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 1.2
                            )),
                        const Spacer(),
                        Icon(PhosphorIcons.funnel(), color: Colors.white24, size: 18),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 30),
                      itemCount: reviews.length,
                      itemBuilder: (context, index) {
                        var data = reviews[index].data() as Map<String, dynamic>;
                        return _buildReviewTile(data);
                      },
                    ),
                  )
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRatingHeader(double avg, int count) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Text(
            avg.toStringAsFixed(1),
            style: GoogleFonts.plusJakartaSans(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -2
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Icon(
                index < avg.floor() ? PhosphorIcons.star(PhosphorIconsStyle.fill) : PhosphorIcons.star(),
                color: accentAmber,
                size: 24,
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(
              "Community Rating • $count Reviews",
              style: GoogleFonts.plusJakartaSans(color: Colors.white38, fontSize: 13, fontWeight: FontWeight.w600)
          ),
        ],
      ),
    );
  }

  Widget _buildReviewTile(Map<String, dynamic> data) {
    String dateStr = "";
    if (data['createdAt'] != null) {
      DateTime dt = (data['createdAt'] as Timestamp).toDate();
      dateStr = DateFormat('MMM dd, yyyy').format(dt);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    height: 44, width: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [primaryBlue.withOpacity(0.2), Colors.purple.withOpacity(0.2)]),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                          data['userName']?[0] ?? "U",
                          style: GoogleFonts.plusJakartaSans(color: primaryBlue, fontWeight: FontWeight.bold)
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['userName'] ?? "Anonymous",
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
                      Text(dateStr, style: GoogleFonts.plusJakartaSans(color: Colors.white24, fontSize: 11)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.greenAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.greenAccent.withOpacity(0.2))
                ),
                child: Row(
                  children: [
                    Text("${data['rating']}", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 2),
                    const Icon(Icons.star, color: Colors.greenAccent, size: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data['comment'] ?? "No comment provided.",
            style: GoogleFonts.plusJakartaSans(color: Colors.white70, height: 1.5, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PhosphorIcons.chatTeardropDots(PhosphorIconsStyle.duotone), size: 80, color: Colors.white10),
          const SizedBox(height: 20),
          Text("No Reviews Yet",
              style: GoogleFonts.plusJakartaSans(fontSize: 20, color: Colors.white24, fontWeight: FontWeight.w800)),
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