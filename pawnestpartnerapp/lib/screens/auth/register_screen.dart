import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'detailed_onboarding_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  // Refined Color Palette to match Splash
  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color deepNavy = const Color(0xFF0D1B2A);
  final Color softPurple = const Color(0xFF6C63FF);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      final String uid = userCredential.user!.uid;
      await FirebaseFirestore.instance.collection('partners').doc(uid).set({
        'uid': uid,
        'businessName': _nameController.text.trim(),
        'whatsapp': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'partner',
        'isApproved': false,
        'createdAt': FieldValue.serverTimestamp(),
        'earnings': 0,
        'todayEarnings': 0,
        'avgRating': 5.0,
        'totalBookings': 0,
      });
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DetailedOnboardingPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? "Authentication failed");
    } catch (e) {
      _showError("An unexpected error occurred");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // Soft neutral background
      body: Stack(
        children: [
          // 1. Dynamic Background Layers
          Positioned(
            top: -50,
            left: -50,
            child: _buildBlurCircle(300, primaryBlue.withOpacity(0.15)),
          ),
          Positioned(
            bottom: 100,
            right: -80,
            child: _buildBlurCircle(250, softPurple.withOpacity(0.15)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    // 2. Animated Header Section
                    _buildHeader(),

                    const SizedBox(height: 40),

                    // 3. Form Container with subtle elevation
                    _buildGlassInput(
                      controller: _nameController,
                      hint: "Business Name",
                      icon: Icons.store_mall_directory_outlined,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 20),
                    _buildGlassInput(
                      controller: _phoneController,
                      hint: "WhatsApp Number",
                      icon: Icons.phone_iphone_rounded,
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.length < 10 ? "Invalid number" : null,
                    ),
                    const SizedBox(height: 20),
                    _buildGlassInput(
                      controller: _emailController,
                      hint: "Email Address",
                      icon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => !v!.contains("@") ? "Invalid email" : null,
                    ),
                    const SizedBox(height: 20),
                    _buildGlassInput(
                      controller: _passwordController,
                      hint: "Password",
                      icon: Icons.lock_open_rounded,
                      isPassword: true,
                      validator: (v) => v!.length < 6 ? "Minimum 6 characters" : null,
                    ),

                    const SizedBox(height: 40),

                    // 4. THE NEW MODEL BUTTON: 3D Gradient "Action" Button
                    _isLoading
                        ? CircularProgressIndicator(color: primaryBlue)
                        : _buildModernButton(),

                    const SizedBox(height: 30),

                    // Footer
                    _buildFooter(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Hero(
          tag: 'app_logo',
          child: Container(
            height: 90,
            width: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: primaryBlue.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                )
              ],
            ),
            child: Icon(Icons.pets_rounded, size: 45, color: primaryBlue),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          "Join the Pack",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: deepNavy,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Start your journey as a PawNest Partner",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.grey[500],
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !_isPasswordVisible,
        keyboardType: keyboardType,
        validator: validator,
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w600,
          color: deepNavy,
        ),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: primaryBlue, size: 22),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(
              _isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: Colors.grey,
            ),
            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          hintStyle: GoogleFonts.plusJakartaSans(
            color: Colors.grey[400],
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildModernButton() {
    return GestureDetector(
      onTap: _register,
      child: Container(
        height: 65,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [primaryBlue, softPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            // Bottom shadow for depth
            BoxShadow(
              color: softPurple.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
            // Inner light highlight for 3D look
            BoxShadow(
              color: Colors.white.withOpacity(0.2),
              blurRadius: 1,
              offset: const Offset(-3, -3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -10,
              top: -10,
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white.withOpacity(0.1),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "GET STARTED",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already part of the family? ",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Text(
            "Log In",
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: primaryBlue,
            ),
          ),
        ),
      ],
    );
  }
}