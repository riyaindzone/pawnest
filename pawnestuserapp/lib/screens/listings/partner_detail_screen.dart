import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/partner_model.dart';
import '../../core/theme.dart';
import 'booking_form_screen.dart';

class PartnerDetailScreen extends StatelessWidget {
  final PartnerModel partner;
  const PartnerDetailScreen({super.key, required this.partner});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Modern App Bar with back button support
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                elevation: 0,
                backgroundColor: AppTheme.primaryBlue,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(partner.profilePic, fit: BoxFit.cover),
                      // Gradient overlay to make back button visible
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black38, Colors.transparent],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Business Name & Rating
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(partner.businessName,
                                style: GoogleFonts.fredoka(fontSize: 28, fontWeight: FontWeight.bold)),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, color: Colors.orange, size: 20),
                                const SizedBox(width: 4),
                                Text(partner.avgRating.toString(),
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      // Location/Address
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.primaryBlue, size: 18),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(partner.address,
                                style: const TextStyle(color: Colors.grey, fontSize: 15)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),
                      Text("About this place",
                          style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(partner.description,
                          style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),

                      const SizedBox(height: 30),
                      Text("Amenities",
                          style: GoogleFonts.fredoka(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),

                      // FIX: The Amenities Section
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: partner.amenities.map((amenity) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FA),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey.withOpacity(0.1)),
                          ),
                          child: Text(
                            amenity,
                            style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87),
                          ),
                        )).toList(),
                      ),

                      const SizedBox(height: 150), // Space for bottom bar
                    ],
                  ),
                ),
              )
            ],
          ),

          // Stylish Bottom Booking Bar
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
              decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))
                  ],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30))
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Price", style: TextStyle(color: Colors.grey, fontSize: 14)),
                        Text("₹${partner.basePrice}",
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 18)
                      ),
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BookingFormScreen(partner: partner))
                      ),
                      child: const Text("BOOK NOW", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}