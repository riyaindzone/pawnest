import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Import your configuration and screens
import 'firebase_options.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/dashboard/partner_nav_wrapper.dart';
import 'screens/auth/waiting_approval_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before the app starts
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set status bar to transparent for a modern, seamless look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  runApp(const PawNestPartnerApp());
}

class PawNestPartnerApp extends StatelessWidget {
  const PawNestPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "PawNest Partner",
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1A73E8),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      // 1. Set the initial route to the Splash Screen
      initialRoute: '/splash',

      // 2. Define all your routes here
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const AuthGate(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const PartnerNavWrapper(),
        '/waiting': (context) => const WaitingApprovalScreen(),
      },
    );
  }
}

/// The AuthGate determines the starting point of the app based on:
/// 1. Authentication Status (Is the user signed in?)
/// 2. Approval Status (Has the Mumbai Team verified this partner?)
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Step 1: User is NOT logged in - show Landing
        if (!snapshot.hasData) {
          return const LandingScreen();
        }

        // Step 2: User IS logged in, now check Firestore for Approval Status
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('partners')
              .doc(snapshot.data!.uid)
              .get(),
          builder: (context, partnerSnapshot) {
            // Show a simple loading indicator while fetching Firestore data
            if (partnerSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (partnerSnapshot.hasData && partnerSnapshot.data!.exists) {
              var data = partnerSnapshot.data!.data() as Map<String, dynamic>;
              bool isApproved = data['isApproved'] ?? false;

              // If Mumbai Team approved them, go to Dashboard. Otherwise, Waiting Screen.
              return isApproved
                  ? const PartnerNavWrapper()
                  : const WaitingApprovalScreen();
            }

            // If user is logged in but no profile exists yet, send to Waiting/Onboarding fallback
            return const WaitingApprovalScreen();
          },
        );
      },
    );
  }
}

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Damru's Photo in a white-bordered circle
            Container(
              height: 160,
              width: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
                image: const DecorationImage(
                  image: AssetImage('assets/damru.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "Damru's PawNest",
              style: GoogleFonts.fredoka(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              "Partner Portal",
              style: TextStyle(
                color: Colors.white70,
                letterSpacing: 2.0,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 60),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1A73E8),
                minimumSize: const Size(260, 60),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "GET STARTED",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text(
                "New Partner? Register Here",
                style: TextStyle(
                  color: Colors.white,
                  decoration: TextDecoration.underline,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}