import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignInProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Text Editing Controllers for email and password
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Obscure password toggle
  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  // Loading state
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void init() {
    emailController.clear();
    passwordController.clear();
    notifyListeners();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  // Sign-in method
  Future<String> signIn() async {
    try {
      _isLoading = true; // Start loading
      notifyListeners();

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // Basic validation
      if (email.isEmpty || password.isEmpty) {
        _isLoading = false; // Stop loading
        notifyListeners();
        return 'Please enter both email and password';
      }

      if (!RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$").hasMatch(email)) {
        _isLoading = false; // Stop loading
        notifyListeners();
        return 'Please enter a valid email address';
      }

      // Attempt Firebase sign-in
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        _isLoading = false; // Stop loading
        notifyListeners();
        return 'Sign-in successful';
      } else {
        _isLoading = false; // Stop loading
        notifyListeners();
        return 'Error: Sign-in failed';
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false; // Stop loading
      notifyListeners();
      return e.message ?? 'An error occurred';
    } catch (e) {
      _isLoading = false; // Stop loading
      notifyListeners();
      return 'Something went wrong. Please try again later';
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
