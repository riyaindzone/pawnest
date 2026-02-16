import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class LiveGalleryView extends StatelessWidget {
  final String bookingId;
  // We keep this as a fallback for the AppBar until data loads
  final String initialPetName;

  const LiveGalleryView({
    super.key,
    required this.bookingId,
    required this.initialPetName
  });

  // Updated Theme Colors for better contrast
  final Color bgGradientStart = const Color(0xFFF1F5F9);
  final Color bgGradientEnd = const Color(0xFFE2E8F0);
  final Color accentBlue = const Color(0xFF0284C7);
  final Color petBadgeColor = const Color(0xFFF97316);
  final Color textMain = const Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgGradientStart, bgGradientEnd],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('updates')
                      .where('bookingId', isEqualTo: bookingId.trim())
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return _buildErrorState(snapshot.error.toString());
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: accentBlue));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return _buildEmptyGallery();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      physics: const BouncingScrollPhysics(),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        var doc = snapshot.data!.docs[index];
                        // We pull the name from the FIRST document to update the UI context if needed
                        return _buildUpdateCard(doc);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: textMain, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text("LIVE UPDATES",
                    style: TextStyle(color: accentBlue, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                // Showing the initial name passed, or "Pet"
                Text(initialPetName,
                    style: TextStyle(color: textMain, fontWeight: FontWeight.w900, fontSize: 22)),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildUpdateCard(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    Timestamp? ts = data['timestamp'] as Timestamp?;


    String dynamicPetName = data['petName'] ?? initialPetName;

    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: accentBlue.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
            child: Image.network(
              data['mediaUrl'],
              height: 350,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PET BADGE using the name from the collection
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: petBadgeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(PhosphorIcons.pawPrint(PhosphorIconsStyle.fill), color: petBadgeColor, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        "$dynamicPetName ",
                        style: TextStyle(color: petBadgeColor, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  data['caption'] ?? "Having a great time!",
                  style: TextStyle(color: textMain, fontSize: 18, height: 1.4, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Divider(color: Colors.grey.withOpacity(0.2)),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatTimestamp(ts),
                      style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const Icon(Icons.favorite, color: Colors.redAccent, size: 22),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return "Just now";
    return DateFormat('h:mm a • d MMM').format(timestamp.toDate());
  }

  Widget _buildEmptyGallery() {
    return Center(
      child: Text("No updates yet for $initialPetName", style: TextStyle(color: textMain)),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(child: Text("Error: $error", style: const TextStyle(color: Colors.red)));
  }
}