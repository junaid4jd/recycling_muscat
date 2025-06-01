import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:recycle_muscat_app_flutter/Screens/login/login_screen.dart';

class SettingsProvider extends ChangeNotifier {
  String name = '';
  String email = '';
  bool isLoading = false;

  SettingsProvider() {
    init();
  }

  void init() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data()!;
          name = data['fullName'] ?? 'No Name';
          email = data['email'] ?? 'No Email';
        } else {
          name = 'No Name';
          email = user.email ?? 'No Email';
        }
      } catch (e) {
        name = 'Error';
        email = 'Error loading email';
        print('⚠️ Error fetching user data: $e');
      }
      notifyListeners();
    }
  }


  Future<void> logout(BuildContext context) async {
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));
    await FirebaseAuth.instance.signOut();

    isLoading = false;
    notifyListeners();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logout successfully')),
    );
  }
}
