import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../requests/booking_requests_page.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  final Color midnightBg = const Color(0xFF0D1B2A);
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color softPurple = const Color(0xFF6C63FF);

  Future<void> _handleSignOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: midnightBg,
      body: Stack(
        children: [
          // Background Glows
          Positioned(top: -50, left: -50, child: _buildGlow(300, primaryBlue.withOpacity(0.12))),
          Positioned(bottom: 100, right: -50, child: _buildGlow(250, softPurple.withOpacity(0.1))),

          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Custom Modern App Bar
              SliverAppBar(
                expandedHeight: 120.0,
                floating: false,
                pinned: true,
                backgroundColor: midnightBg.withOpacity(0.8),
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: false,
                  titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  title: Text("Partner Hub",
                      style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800, color: Colors.white, fontSize: 20)),
                ),
                actions: [
                  IconButton(
                    icon: Icon(PhosphorIcons.signOut(), color: Colors.redAccent),
                    onPressed: () => _handleSignOut(context),
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance.collection('partners').doc(uid).snapshots(),
                  builder: (context, partnerSnapshot) {
                    if (partnerSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: Padding(
                        padding: EdgeInsets.all(50.0),
                        child: CircularProgressIndicator(color: Colors.white),
                      ));
                    }

                    var partnerData = partnerSnapshot.data?.data() as Map<String, dynamic>? ?? {};

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCarousel(),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 25),
                              _buildEarningsCard(
                                partnerData['earnings']?.toString() ?? "0",
                                partnerData['todayEarnings']?.toString() ?? "0",
                                partnerData['totalBookings']?.toString() ?? "0",
                                partnerData['avgRating']?.toString() ?? "5.0",
                              ),

                              const SizedBox(height: 35),
                              Text("Quick Actions",
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                              const SizedBox(height: 15),

                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('bookings')
                                    .where('partnerId', isEqualTo: uid)
                                    .snapshots(),
                                builder: (context, bookingSnapshot) {
                                  int pendingCount = 0;
                                  int activeCount = 0;

                                  if (bookingSnapshot.hasData) {
                                    pendingCount = bookingSnapshot.data!.docs
                                        .where((doc) => doc['status'] == 'pending').length;
                                    activeCount = bookingSnapshot.data!.docs
                                        .where((doc) => doc['status'] == 'accepted').length;
                                  }

                                  return GridView.count(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 15,
                                    crossAxisSpacing: 15,
                                    childAspectRatio: 1.1,
                                    children: [
                                      _actionCard(
                                        context,
                                        "Pending\nRequests",
                                        pendingCount.toString(),
                                        const Color(0xFFFF9F1C),
                                        PhosphorIcons.clockCounterClockwise(),
                                        const BookingRequestsPage(),
                                      ),
                                      _actionCard(
                                        context,
                                        "Active\nBoarding",
                                        activeCount.toString(),
                                        const Color(0xFF2EC4B6),
                                        PhosphorIcons.dog(),
                                        const BookingRequestsPage(),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel() {
    // Direct high-res links for Pet Boarding context
    final List<String> imgList = [
      'https://images.unsplash.com/photo-1516733725897-1aa73b87c8e8?q=80&w=1000&auto=format&fit=crop', // Golden Retriever
      'https://images.unsplash.com/photo-1541364983171-a8ba01e95cfc?q=80&w=1000&auto=format&fit=crop', // Dog in garden
      'https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?q=80&w=1000&auto=format&fit=crop', // Playful pup
    ];

    return CarouselSlider(
      options: CarouselOptions(
        height: 180.0,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        viewportFraction: 0.92,
        enlargeCenterPage: true,
        enlargeStrategy: CenterPageEnlargeStrategy.height,
      ),
      items: imgList.map((url) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.0),
            child: Stack(
              children: [
                // The Actual Image
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  // Loading State
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.white.withOpacity(0.05),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
                      ),
                    );
                  },
                  // Error State (If URL fails)
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white10,
                    child: const Center(child: Icon(Icons.broken_image, color: Colors.white24)),
                  ),
                ),

                // Gradient Overlay for better contrast
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                // Optional: Add a small tag or text on the banner
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Text(
                    "Partner Spotlight",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEarningsCard(String total, String today, String bookings, String rating) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryBlue, softPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: softPurple.withOpacity(0.3), blurRadius: 25, offset: const Offset(0, 12))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Wallet Balance", style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
              Icon(PhosphorIcons.wallet(), color: Colors.white, size: 24),
            ],
          ),
          const SizedBox(height: 8),
          Text("₹$total", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1)),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem("Today", "₹$today"),
                _divider(),
                _statItem("Bookings", bookings),
                _divider(),
                _statItem("Rating", "$rating ★"),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 25, color: Colors.white12);

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _actionCard(BuildContext context, String title, String count, Color accentColor, IconData icon, Widget target) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => target)),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(count, style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.w500, height: 1.2)),
              ],
            ),
          ],
        ),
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