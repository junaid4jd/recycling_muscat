// lib/main_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/constants/app_lists.dart';
import 'package:recycle_muscat_app_flutter/provider/bottom_nav_bar_provider.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomNav = Provider.of<BottomNavProvider>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color(0xFF059669),
        centerTitle:  bottomNav.currentIndex == 1 ||  bottomNav.currentIndex == 2 ? false : true,
        title: Text(
          bottomNav.currentIndex == 0 ? 'Welcome to Recycle Muscat' :
          bottomNav.currentIndex == 1 ? 'Profile' : 'Settings',

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: pages[bottomNav.currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        elevation: 10,
        currentIndex: bottomNav.currentIndex,
        onTap: (index) => bottomNav.setIndex(index),
        selectedItemColor: AppColors.greenColor,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
