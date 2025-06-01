import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserAchievementService {
  static Future<List<Map<String, dynamic>>> getUserAchievements(int totalScans,
      int itemsRecycled, double co2Saved, int streak) async {
    return [
      {
        'title': 'First Scan',
        'description': 'Scan your first item',
        'icon': Icons.star,
        'earned': totalScans > 0,
        'progress': totalScans >= 1 ? 1.0 : totalScans / 1.0,
        'target': 1,
        'category': 'beginner'
      },
      {
        'title': 'Scanner',
        'description': 'Scan 10 items',
        'icon': Icons.qr_code_scanner,
        'earned': totalScans >= 10,
        'progress': totalScans >= 10 ? 1.0 : totalScans / 10.0,
        'target': 10,
        'category': 'scanning'
      },
      {
        'title': 'Eco Beginner',
        'description': 'Recycle 5 items',
        'icon': Icons.eco,
        'earned': itemsRecycled >= 5,
        'progress': itemsRecycled >= 5 ? 1.0 : itemsRecycled / 5.0,
        'target': 5,
        'category': 'recycling'
      },
      {
        'title': 'Recycling Pro',
        'description': 'Recycle 25 items',
        'icon': Icons.recycling,
        'earned': itemsRecycled >= 25,
        'progress': itemsRecycled >= 25 ? 1.0 : itemsRecycled / 25.0,
        'target': 25,
        'category': 'recycling'
      },
      {
        'title': 'Planet Saver',
        'description': 'Save 10kg CO₂',
        'icon': Icons.public,
        'earned': co2Saved >= 10,
        'progress': co2Saved >= 10 ? 1.0 : co2Saved / 10.0,
        'target': 10,
        'category': 'environmental'
      },
      {
        'title': 'Streak Master',
        'description': 'Maintain 7-day streak',
        'icon': Icons.local_fire_department,
        'earned': streak >= 7,
        'progress': streak >= 7 ? 1.0 : streak / 7.0,
        'target': 7,
        'category': 'consistency'
      },
      {
        'title': 'Eco Champion',
        'description': 'Recycle 50 items',
        'icon': Icons.emoji_events,
        'earned': itemsRecycled >= 50,
        'progress': itemsRecycled >= 50 ? 1.0 : itemsRecycled / 50.0,
        'target': 50,
        'category': 'achievement'
      },
      {
        'title': 'Super Scanner',
        'description': 'Scan 100 items',
        'icon': Icons.speed,
        'earned': totalScans >= 100,
        'progress': totalScans >= 100 ? 1.0 : totalScans / 100.0,
        'target': 100,
        'category': 'scanning'
      },
    ];
  }

  static Future<void> checkAndUnlockAchievements(String userId,
      int totalScans, int itemsRecycled, double co2Saved, int streak) async {
    try {
      final achievements = await getUserAchievements(
          totalScans, itemsRecycled, co2Saved, streak);
      final firestore = FirebaseFirestore.instance;

      for (var achievement in achievements) {
        if (achievement['earned']) {
          // Check if achievement is already unlocked
          final existingDoc = await firestore
              .collection('user_achievements')
              .where('userId', isEqualTo: userId)
              .where('achievementId', isEqualTo: achievement['title'])
              .get();

          if (existingDoc.docs.isEmpty) {
            // Unlock new achievement
            await firestore.collection('user_achievements').add({
              'userId': userId,
              'achievementId': achievement['title'],
              'title': achievement['title'],
              'description': achievement['description'],
              'category': achievement['category'],
              'unlockedAt': FieldValue.serverTimestamp(),
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }
      }
    } catch (e) {
      print('Error checking achievements: $e');
    }
  }
}
