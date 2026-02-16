import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import 'live_gallery_view.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      // A soft, colorful gradient background for the whole page
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFDFCFB), // Soft white
              Color(0xFFE2D1F9), // Very light purple
              Color(0xFFE5EEFF), // Soft blue tint
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('bookings')
                      .where('userId', isEqualTo: user?.uid)
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text("Error: ${snapshot.error}"));
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        var booking = snapshot.data!.docs[index];
                        return _buildBookingCard(context, booking);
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(25.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "My Pet Stays",
            style: GoogleFonts.fredoka(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 5),
          const Text("Track your furry friend's adventures",
              style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String status = data['status'] ?? 'pending';

    // Safe Date Parsing
    String dateRange = "Dates not set";
    if (data['startDate'] != null && data['endDate'] != null) {
      DateTime start = (data['startDate'] as Timestamp).toDate();
      DateTime end = (data['endDate'] as Timestamp).toDate();
      dateRange = "${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9), // Glassy effect
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _getFeedbackColor(status).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _handleNavigation(context, doc.id, data, status),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _petAvatar(data['petName'] ?? "P"),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['businessName'] ?? "Hostel Stay",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                          Text("Stay for ${data['petName']}",
                              style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                        ],
                      ),
                    ),
                    _statusBadge(status),
                  ],
                ),
                const Divider(height: 30, thickness: 0.5),
                Row(
                  children: [
                    _infoIcon(Icons.calendar_month, dateRange),
                    const Spacer(),
                    Text("₹${data['totalPrice']}",
                        style: GoogleFonts.fredoka(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 15),
                _actionFooter(status, doc.id, context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI HELPER COMPONENTS ---

  Widget _petAvatar(String name) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primaryBlue, Colors.blueAccent]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Text(name[0],
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color = _getFeedbackColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  Widget _infoIcon(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _actionFooter(String status, String bookingId, BuildContext context) {
    Color color = _getFeedbackColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(_getFeedbackIcon(status), size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _getFeedbackText(status),
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          if (status == 'pending')
            IconButton(
              onPressed: () => _confirmCancel(context, bookingId),
              icon: const Icon(Icons.cancel, color: Colors.red, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            )
          else
            const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
        ],
      ),
    );
  }

  // --- LOGIC HELPERS ---

  void _handleNavigation(BuildContext context, String id, Map data, String status) {
    if (status == 'rejected') return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveGalleryView(
          bookingId: id,
          // CHANGE 'petName' TO 'initialPetName' HERE:
          initialPetName: data['petName'] ?? "Pet",
        ),
      ),
    );
  }

  Color _getFeedbackColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'accepted': return Colors.blue;
      case 'active': return Colors.purple;
      case 'completed': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.blueGrey;
    }
  }

  IconData _getFeedbackIcon(String status) {
    if (status == 'pending') return Icons.hourglass_top;
    if (status == 'completed') return Icons.stars;
    return Icons.videocam;
  }

  String _getFeedbackText(String status) {
    if (status == 'pending') return "Awaiting host confirmation";
    if (status == 'accepted') return "Ready for check-in!";
    if (status == 'active') return "Live! View photos now";
    if (status == 'completed') return "Stay finished. Leave a review?";
    return "This request was declined";
  }

  void _confirmCancel(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Cancel?"),
        content: const Text("Cancel this booking request?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("No")),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance.collection('bookings').doc(id).delete();
              Navigator.pop(ctx);
            },
            child: const Text("Yes, Cancel", style: TextStyle(color: Colors.red)),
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
          Icon(Icons.pets, size: 100, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 20),
          const Text("No adventures yet!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const Text("Your bookings will sparkle here.", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}