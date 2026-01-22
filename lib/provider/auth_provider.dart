import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  String? _role; // Stores 'teacher' or 'student'
  bool _isLoading = true; // Start true to check auth status on app start

  User? get user => _user;
  String? get role => _role;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkCurrentUser();
  }

  // Check if user is already logged in when app opens
  Future<void> _checkCurrentUser() async {
    _user = _auth.currentUser;
    if (_user != null) {
      await _fetchUserRole(_user!.uid);
    }
    _isLoading = false;
    notifyListeners();
  }

  // Helper to get role from Firestore
  Future<void> _fetchUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _role = doc['role']; // This field must exist in your database
      }
    } catch (e) {
      print("Error fetching role: $e");
    }
  }

  // Login Function
  Future<String?> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = result.user;
      await _fetchUserRole(_user!.uid); // Critical: Get role after login

      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign Up Function
  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required String role, // 'teacher' or 'student'
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // 1. Create User in Auth
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Create User Profile in Firestore (Database)
      await _db.collection('users').doc(result.user!.uid).set({
        'uid': result.user!.uid,
        'email': email,
        'name': name,
        'role': role, // <--- This determines their dashboard
        'createdAt': FieldValue.serverTimestamp(),
      });

      _user = result.user;
      _role = role;
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
    _user = null;
    _role = null;
    notifyListeners();
  }
}
