import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

class WaitingApprovalScreen extends StatefulWidget {
  const WaitingApprovalScreen({super.key});

  @override
  State<WaitingApprovalScreen> createState() => _WaitingApprovalScreenState();
}

class _WaitingApprovalScreenState extends State<WaitingApprovalScreen> with SingleTickerProviderStateMixin {
  bool _isChecking = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // Midnight Theme Colors
  final Color midnightBg = const Color(0xFF0D1B2A); // Matching your Splash
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color accentOrange = const Color(0xFFFF9F1C);

  Future<void> _checkApprovalStatus() async {
    setState(() => _isChecking = true);
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('partners').doc(uid).get();

      if (doc.exists) {
        bool isApproved = doc.get('isApproved') ?? false;
        if (isApproved) {
          if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          _showSnackBar("Still under review by Mumbai Team", accentOrange);
        }
      }
    } catch (e) {
      _showSnackBar("Connection Error", Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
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
          // 1. Dynamic Background Accents (Blue & Orange Glow)
          Positioned(
            top: -100,
            left: -50,
            child: _buildGlow(350, primaryBlue.withOpacity(0.15)),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: _buildGlow(300, accentOrange.withOpacity(0.1)),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 2. The Animated Status Hub
                  ScaleTransition(
                    scale: Tween(begin: 1.0, end: 1.05).animate(
                      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                    ),
                    child: Container(
                      height: 140,
                      width: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: accentOrange.withOpacity(0.3), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: accentOrange.withOpacity(0.1),
                            blurRadius: 40,
                            spreadRadius: 5,
                          )
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          PhosphorIcons.clockClockwise(PhosphorIconsStyle.duotone),
                          size: 75,
                          color: accentOrange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),

                  // 3. Typography
                  Text(
                    "Verification in Progress",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "Our Mumbai Team is currently reviewing your partner application. This keeps our furry friends safe!",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.6),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 35),

                  // 4. Info Card (Glassmorphism)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: primaryBlue),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            "Average approval time: 12-24 hours",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 5. Action Button (Neuromorphic Glow)
                  _isChecking
                      ? const CircularProgressIndicator(color: Colors.white)
                      : _buildModernButton(),

                  const SizedBox(height: 25),

                  TextButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      if (mounted) Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Text(
                      "Logout & Check Later",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withOpacity(0.5),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildModernButton() {
    return InkWell(
      onTap: _checkApprovalStatus,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 60,
        width: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh_rounded, color: midnightBg),
              const SizedBox(width: 10),
              Text(
                "REFRESH STATUS",
                style: GoogleFonts.plusJakartaSans(
                  color: midnightBg,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}