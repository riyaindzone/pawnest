import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Login Logic
  Future<String?> login(String email, String password) async {
    try {
      UserCredential userCred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);

      // Check role in Firestore
      DocumentSnapshot doc = await _db.collection('users').doc(userCred.user!.uid).get();

      if (doc.exists && doc['role'] == 'user') {
        return null; // Success
      } else {
        await _auth.signOut();
        return "Access Denied: You are not registered as a User.";
      }
    } catch (e) {
      return e.toString();
    }
  }

  // Register Logic
  Future<String?> register(String email, String password, String name) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      // Create the User document in Firestore
      await _db.collection('users').doc(userCred.user!.uid).set({
        'uid': userCred.user!.uid,
        'fullName': name,
        'email': email,
        'role': 'user', // Essential for the Admin/Partner sync
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}