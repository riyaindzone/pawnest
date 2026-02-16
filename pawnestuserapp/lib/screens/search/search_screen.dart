import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../models/partner_model.dart';
import '../../core/theme.dart';
import '../listings/partner_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = "";
  String _sortBy = "None";
  RangeValues _priceRange = const RangeValues(0, 5000);
  double _minRating = 0.0;

  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradient background to make the UI pop
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Discover Hostels",
            style: GoogleFonts.fredoka(color: const Color(0xFF2D3142), fontWeight: FontWeight.bold, fontSize: 24)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: Icon(PhosphorIcons.sliders(), color: AppTheme.primaryBlue, size: 20),
                onPressed: _showFilterBottomSheet,
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // 1. Neon Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                decoration: InputDecoration(
                  hintText: "Search city, landmark, or hostel...",
                  prefixIcon: Icon(PhosphorIcons.magnifyingGlass(), color: AppTheme.primaryBlue),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // 2. Dynamic Sort Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _filterChip("🌈 All", "None"),
                const SizedBox(width: 10),
                _filterChip("💰 Budget Friendly", "Price"),
                const SizedBox(width: 10),
                _filterChip("⭐ Best Rated", "Rating"),
              ],
            ),
          ),

          // 3. Results
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('partners')
                  .where('isApproved', isEqualTo: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildNoResults("We couldn't find any hosts yet.");
                }

                List<PartnerModel> partners = snapshot.data!.docs
                    .map((doc) => PartnerModel.fromFirestore(doc))
                    .where((p) {
                  bool matchesSearch = p.businessName.toLowerCase().contains(_searchQuery) ||
                      p.address.toLowerCase().contains(_searchQuery);
                  bool matchesPrice = p.basePrice >= _priceRange.start && p.basePrice <= _priceRange.end;
                  bool matchesRating = p.avgRating >= _minRating;
                  return matchesSearch && matchesPrice && matchesRating;
                }).toList();

                if (_sortBy == "Price") {
                  partners.sort((a, b) => a.basePrice.compareTo(b.basePrice));
                } else if (_sortBy == "Rating") {
                  partners.sort((a, b) => b.avgRating.compareTo(a.avgRating));
                }

                if (partners.isEmpty) return _buildNoResults("No hostels match your filters!");

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  physics: const BouncingScrollPhysics(),
                  itemCount: partners.length,
                  itemBuilder: (context, index) => _buildSearchCard(partners[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- REFINED UI COMPONENTS ---

  Widget _filterChip(String label, String value) {
    bool isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: [AppTheme.primaryBlue, const Color(0xFF6C63FF)])
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold, fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchCard(PartnerModel partner) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PartnerDetailScreen(partner: partner))),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: Image.network(partner.profilePic, height: 160, width: double.infinity, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 15, right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
                        Text(" ${partner.avgRating}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(partner.businessName, style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(partner.address, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("₹${partner.basePrice}", style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 20)),
                      const Text("/day", style: TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PhosphorIcons.magnifyingGlassPlus(), size: 80, color: Colors.grey[300]),
          const SizedBox(height: 15),
          Text(message, style: GoogleFonts.fredoka(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  // --- FILTER SHEET ---
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 20),
            Text("Tailor your search", style: GoogleFonts.fredoka(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _filterTitle("Daily Budget"),
            RangeSlider(
              values: _priceRange,
              min: 0, max: 5000,
              divisions: 20,
              activeColor: AppTheme.primaryBlue,
              labels: RangeLabels("₹${_priceRange.start.round()}", "₹${_priceRange.end.round()}"),
              onChanged: (val) => setState(() => _priceRange = val),
            ),
            const SizedBox(height: 20),
            _filterTitle("Experience Rating"),
            Slider(
              value: _minRating,
              min: 0, max: 5,
              divisions: 5,
              activeColor: Colors.orange,
              onChanged: (val) => setState(() => _minRating = val),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
              child: const Text("Show Hostels", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  Widget _filterTitle(String text) => Text(text, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87));
}