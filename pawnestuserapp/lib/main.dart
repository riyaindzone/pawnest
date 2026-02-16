import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pawnestuserapp/screens/auth/splash_screen.dart';
import 'firebase_options.dart';
import 'core/theme.dart';
import 'screens/nav_wrapper.dart';
import 'screens/auth/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PawNestUserApp());
}

class PawNestUserApp extends StatelessWidget {
  const PawNestUserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawNest Parent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Using our modern bright theme
      home: const SplashScreen(),
    );
  }
}