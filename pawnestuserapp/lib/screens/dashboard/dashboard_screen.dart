import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme.dart';
import '../../models/partner_model.dart';
import '../listings/partner_detail_screen.dart';
import '../search/search_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PageController _carouselController = PageController();

  // FIX: Using ValueNotifier prevents the entire Dashboard from rebuilding.
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);
  Timer? _autoScrollTimer;

  final List<String> _carouselImages = [
    "https://images.unsplash.com/photo-1548191265-cc70d3d45ba1?q=80&w=1000&auto=format&fit=crop",
    "https://images.unsplash.com/photo-1516734212186-a967f81ad0d7?q=80&w=1000&auto=format&fit=crop",
    "https://images.unsplash.com/photo-1601758124510-52d02ddb7cbd?q=80&w=1000&auto=format&fit=crop",
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_carouselController.hasClients) {
        int nextPage = _currentPageNotifier.value + 1;
        if (nextPage >= _carouselImages.length) nextPage = 0;

        _carouselController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _carouselController.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  void _handleSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text("Sign Out", style: GoogleFonts.fredoka(fontWeight: FontWeight.bold)),
        content: const Text("Ready to leave PawNest? Buddy will miss you! 🐾"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Stay")),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await FirebaseAuth.instance.signOut();
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F4FF), Color(0xFFFDFCFB), Color(0xFFE2D1F9)],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeroSection(context),
              const SizedBox(height: 25),
              _buildSectionHeader("Our Services", null),
              _buildServiceGrid(context),
              const SizedBox(height: 30),
              _buildSectionHeader("Top Rated Stays", () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen()));
              }),
              _buildHostelStream(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String displayName = user?.displayName?.split(' ')[0] ?? 'Parent';

    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            controller: _carouselController,
            itemCount: _carouselImages.length,
            onPageChanged: (int page) => _currentPageNotifier.value = page,
            itemBuilder: (context, index) {
              return Image.network(_carouselImages[index], fit: BoxFit.cover, width: double.infinity);
            },
          ),
          _buildHeroOverlay(displayName),
          _buildCarouselDots(),
        ],
      ),
    );
  }

  Widget _buildHeroOverlay(String name) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withOpacity(0.4), Colors.transparent, const Color(0xFFF0F4FF)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 60, 25, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Text("Hello, $name! 👋", style: GoogleFonts.fredoka(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                GestureDetector(
                  onTap: () => _handleSignOut(context),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.25),
                    child: Icon(PhosphorIcons.signOut(), color: Colors.white, size: 20),
                  ),
                )
              ],
            ),
            const SizedBox(height: 40),
            Text(
              "Give Buddy the\nBest Staycation!",
              style: GoogleFonts.fredoka(
                color: Colors.white, fontSize: 32, height: 1.1, fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarouselDots() {
    return Positioned(
      bottom: 40,
      left: 25,
      child: ValueListenableBuilder<int>(
        valueListenable: _currentPageNotifier,
        builder: (context, activeIndex, _) {
          return Row(
            children: List.generate(_carouselImages.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(right: 5),
                height: 6,
                width: activeIndex == index ? 24 : 6,
                decoration: BoxDecoration(
                  color: activeIndex == index ? AppTheme.primaryBlue : Colors.white70,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildServiceGrid(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        physics: const BouncingScrollPhysics(),
        children: [
          _buildServiceCard('Hostels', PhosphorIcons.houseLine(), const Color(0xFFE8F1FF), AppTheme.primaryBlue, true,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen()))
          ),
          _buildServiceCard('Training', PhosphorIcons.target(), const Color(0xFFF5F5F5), Colors.grey, false),
          _buildServiceCard('Walking', PhosphorIcons.sneakerMove(), const Color(0xFFF5F5F5), Colors.grey, false),
          _buildServiceCard('Vets', PhosphorIcons.firstAidKit(), const Color(0xFFF5F5F5), Colors.grey, false),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String title, IconData icon, Color bg, Color accent, bool isAvailable, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: isAvailable ? onTap : null,
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Opacity(
          opacity: isAvailable ? 1.0 : 0.6,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHostelStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('partners')
          .where('isApproved', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState();

        return ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var partner = PartnerModel.fromFirestore(snapshot.data!.docs[index]);
            return _buildFancyPartnerCard(context, partner);
          },
        );
      },
    );
  }

  Widget _buildFancyPartnerCard(BuildContext context, PartnerModel partner) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PartnerDetailScreen(partner: partner))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Hero(
              tag: partner.uid,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                child: Image.network(partner.profilePic, width: double.infinity, height: 180, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(partner.businessName, style: GoogleFonts.fredoka(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 6),
                        Text(partner.address, style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1),
                      ],
                    ),
                  ),
                  Text("₹${partner.basePrice}", style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback? onAll) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.bold)),
          if (onAll != null)
            GestureDetector(
              onTap: onAll,
              child: const Text("View All", style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(PhosphorIcons.smileySad(), size: 60, color: Colors.grey.shade300),
        const Text("No active hosts found.", style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}