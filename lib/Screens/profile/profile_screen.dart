import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/Screens/login/login_screen.dart';
import 'package:recycle_muscat_app_flutter/services/user_achievement_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? currentUser;
  Map<String, dynamic>? userData;
  bool isLoading = true;
  int totalScans = 0;
  int itemsRecycled = 0;
  double co2Saved = 0.0;
  int currentStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      currentUser = _auth.currentUser;
      if (currentUser != null) {
        // Load user profile data
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .get();

        if (userDoc.exists) {
          userData = userDoc.data() as Map<String, dynamic>;
        }

        // Load user activity stats
        await _loadUserStats();

        // Calculate current streak
        currentStreak = await _calculateStreak();
      }
    } catch (e) {
      print('Error loading user data: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _loadUserStats() async {
    try {
      // Get user's recycling activities from barcode scans
      QuerySnapshot scanActivities = await _firestore
          .collection('user_scan_activities')
          .where('userId', isEqualTo: currentUser!.uid)
          .get();

      QuerySnapshot recycleActivities = await _firestore
          .collection('user_recycle_activities')
          .where('userId', isEqualTo: currentUser!.uid)
          .get();

      totalScans = scanActivities.docs.length;
      itemsRecycled = recycleActivities.docs.length;

      // Calculate real CO2 saved based on actual recycled items
      double calculatedCO2 = 0.0;
      for (var doc in recycleActivities.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final itemType = data['itemType'] ?? 'unknown';
        // Different items save different amounts of CO2
        switch (itemType.toLowerCase()) {
          case 'plastic':
            calculatedCO2 += 0.8; // 0.8kg CO2 per plastic item
            break;
          case 'glass':
            calculatedCO2 += 0.3; // 0.3kg CO2 per glass item
            break;
          case 'metal':
            calculatedCO2 += 2.1; // 2.1kg CO2 per metal item
            break;
          case 'paper':
            calculatedCO2 += 0.9; // 0.9kg CO2 per paper item
            break;
          default:
            calculatedCO2 += 0.5; // Default 0.5kg CO2
        }
      }
      co2Saved = calculatedCO2;
    } catch (e) {
      print('Error loading user stats: $e');
      // Keep zeros if error occurs - real data approach
      totalScans = 0;
      itemsRecycled = 0;
      co2Saved = 0.0;
    }
  }

  // Add method to record scanning activity
  Future<void> recordScanActivity(String barcode, String itemName,
      String itemType, bool isRecyclable) async {
    try {
      await _firestore.collection('user_scan_activities').add({
        'userId': currentUser!.uid,
        'barcode': barcode,
        'itemName': itemName,
        'itemType': itemType,
        'isRecyclable': isRecyclable,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // If item is recyclable, also add to recycle activities
      if (isRecyclable) {
        await _firestore.collection('user_recycle_activities').add({
          'userId': currentUser!.uid,
          'barcode': barcode,
          'itemName': itemName,
          'itemType': itemType,
          'timestamp': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Reload stats to reflect new activity
      await _loadUserStats();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error recording scan activity: $e');
    }
  }

  // Calculate streak based on recent activity
  Future<int> _calculateStreak() async {
    try {
      final now = DateTime.now();
      int streak = 0;

      // Check each day going backwards
      for (int i = 0; i < 30; i++) {
        final checkDate = now.subtract(Duration(days: i));
        final startOfDay = DateTime(
            checkDate.year, checkDate.month, checkDate.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        final dayActivities = await _firestore
            .collection('user_scan_activities')
            .where('userId', isEqualTo: currentUser!.uid)
            .where(
            'timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
            .get();

        if (dayActivities.docs.isNotEmpty) {
          streak++;
        } else if (i > 0) {
          // Break streak if no activity found and it's not today
          break;
        }
      }

      return streak;
    } catch (e) {
      print('Error calculating streak: $e');
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: currentUser == null ? _buildSignInPrompt() : _buildProfileContent(),
    );
  }

  Widget _buildSignInPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 100,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'Sign In Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please sign in to view your profile and track your recycling progress',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.greenColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header
          _buildProfileHeader(),

          // Stats Cards
          _buildStatsSection(),

          // Achievements Section
          _buildAchievementsSection(),

          // Profile Menu
          _buildProfileMenu(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.greenColor,
            AppColors.greenColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 47,
              backgroundColor: Colors.grey.shade200,
              child: Icon(
                Icons.person,
                size: 50,
                color: AppColors.greenColor,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userData?['name'] ?? currentUser?.displayName ?? 'User',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            userData?['email'] ?? currentUser?.email ?? '',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Eco Warrior',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Impact',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Items Scanned',
                  totalScans.toString(),
                  Icons.qr_code_scanner,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Items Recycled',
                  itemsRecycled.toString(),
                  Icons.recycling,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'CO₂ Saved',
                  '${co2Saved.toStringAsFixed(1)} kg',
                  Icons.eco,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Streak',
                  '$currentStreak days',
                  Icons.local_fire_department,
                  Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon,
      Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: UserAchievementService.getUserAchievements(
          totalScans, itemsRecycled, co2Saved, currentStreak),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final achievements = snapshot.data ?? [];

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Achievements',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${achievements
                        .where((a) => a['earned'])
                        .length}/${achievements.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final achievement = achievements[index];
                    final isEarned = achievement['earned'] as bool;
                    final progress = achievement['progress'] as double;

                    return Container(
                      width: 90,
                      margin: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => _showAchievementDetails(achievement),
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: isEarned
                                        ? AppColors.greenColor
                                        : Colors.grey.shade200,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    achievement['icon'] as IconData,
                                    color: isEarned
                                        ? Colors.white
                                        : Colors.grey.shade400,
                                    size: 32,
                                  ),
                                ),
                                if (!isEarned)
                                  Positioned.fill(
                                    child: CircularProgressIndicator(
                                      value: progress,
                                      strokeWidth: 3,
                                      backgroundColor: Colors.grey.shade300,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.greenColor.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              achievement['title'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isEarned
                                    ? Colors.black87
                                    : Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileMenu() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Settings',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildMenuTile(
            'Edit Profile',
            Icons.edit,
                () => _showEditProfileDialog(),
          ),
          _buildMenuTile(
            'Recycling History',
            Icons.history,
                () => _showRecyclingHistory(),
          ),
          _buildMenuTile(
            'Environmental Tips',
            Icons.lightbulb_outline,
                () => _showEnvironmentalTips(),
          ),
          _buildMenuTile(
            'Share App',
            Icons.share,
                () => _shareApp(),
          ),
          _buildMenuTile(
            'Privacy Policy',
            Icons.privacy_tip,
                () => _showPrivacyPolicy(),
          ),
          _buildMenuTile(
            'Sign Out',
            Icons.logout,
                () => _signOut(),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(String title, IconData icon, VoidCallback onTap,
      {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive ? Colors.red : AppColors.greenColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? Colors.red : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey.shade400,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: Colors.white,
        onTap: onTap,
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: userData?['name'] ?? '');
    final phoneController = TextEditingController(
        text: userData?['phone'] ?? '');
    final locationController = TextEditingController(
        text: userData?['location'] ?? '');

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Edit Profile'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await _firestore
                        .collection('users')
                        .doc(currentUser!.uid)
                        .update({
                      'name': nameController.text.trim(),
                      'phone': phoneController.text.trim(),
                      'location': locationController.text.trim(),
                      'updatedAt': FieldValue.serverTimestamp(),
                    });

                    Navigator.pop(context);
                    _loadUserData(); // Reload user data

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Profile updated successfully')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error updating profile: $e')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.greenColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showRecyclingHistory() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Recycling History'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('user_scan_activities')
                    .where(
                    'userId', isEqualTo: currentUser?.uid) // Add null check
                    .orderBy('timestamp', descending: true)
                    .limit(20)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Error loading history');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final activities = snapshot.data?.docs ?? [];

                  if (activities.isEmpty) {
                    return const Center(
                        child: Text('No recycling history yet'));
                  }

                  return ListView.builder(
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      final activity = activities[index].data() as Map<
                          String,
                          dynamic>;
                      return ListTile(
                        leading: Icon(
                          activity['isRecyclable'] ? Icons.check_circle : Icons
                              .qr_code_scanner,
                          color: activity['isRecyclable']
                              ? Colors.green
                              : Colors
                              .blue,
                        ),
                        title: Text(activity['itemName'] ?? 'Unknown Item'),
                        subtitle: Text(
                          activity['isRecyclable'] ? 'Recycled' : 'Scanned',
                        ),
                        trailing: Text(
                          _formatDate(activity['timestamp']),
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showEnvironmentalTips() {
    final tips = [
      {
        'title': 'Reduce Plastic Usage',
        'description': 'Carry reusable bags and water bottles to minimize single-use plastics.',
        'icon': Icons.shopping_bag,
        'category': 'Plastic Reduction'
      },
      {
        'title': 'Proper Waste Separation',
        'description': 'Sort your waste into recyclables, compostables, and general waste.',
        'icon': Icons.sort,
        'category': 'Waste Management'
      },
      {
        'title': 'Home Composting',
        'description': 'Turn organic kitchen waste into nutrient-rich soil for plants.',
        'icon': Icons.compost,
        'category': 'Composting'
      },
      {
        'title': 'Choose Minimal Packaging',
        'description': 'Buy products with less packaging or packaging made from recycled materials.',
        'icon': Icons.inventory_2,
        'category': 'Smart Shopping'
      },
      {
        'title': 'Donate Instead of Discarding',
        'description': 'Give away items you no longer need instead of throwing them away.',
        'icon': Icons.volunteer_activism,
        'category': 'Reuse'
      },
      {
        'title': 'Energy Conservation',
        'description': 'Use LED bulbs and unplug devices when not in use to save energy.',
        'icon': Icons.energy_savings_leaf,
        'category': 'Energy'
      },
    ];

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Environmental Tips'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: ListView.builder(
                itemCount: tips.length,
                itemBuilder: (context, index) {
                  final tip = tips[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                tip['icon'] as IconData,
                                color: AppColors.greenColor,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tip['title'] as String,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      tip['category'] as String,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tip['description'] as String,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _shareApp() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Share Recycle Muscat'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'Help spread environmental awareness! Share this app with your friends and family.'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildShareOption(
                        Icons.message, 'SMS', () => _shareViaSMS()),
                    _buildShareOption(
                        Icons.email, 'Email', () => _shareViaEmail()),
                    _buildShareOption(
                        Icons.copy, 'Copy Link', () => _copyAppLink()),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Widget _buildShareOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.greenColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.greenColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _shareViaSMS() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SMS sharing would open messaging app')),
    );
  }

  void _shareViaEmail() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email sharing would open email app')),
    );
  }

  void _copyAppLink() {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('App link copied to clipboard!')),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Privacy Policy'),
            content: const SingleChildScrollView(
              child: Text(
                'Your privacy is important to us. This app collects minimal data necessary for functionality...',
                style: TextStyle(fontSize: 14),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Sign Out'),
            content: const Text('Are you sure you want to sign out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await _auth.signOut();
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Sign Out'),
              ),
            ],
          ),
    );
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAchievementDetails(Map<String, dynamic> achievement) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Row(
              children: [
                Icon(
                  achievement['icon'] as IconData,
                  color: achievement['earned'] ? AppColors.greenColor : Colors
                      .grey,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    achievement['title'],
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement['description'],
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                if (!achievement['earned']) ...[
                  Text(
                    'Progress: ${(achievement['progress'] * 100).toInt()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: achievement['progress'],
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.greenColor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Target: ${achievement['target']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ] else
                  ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.greenColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: AppColors.greenColor,
                              size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'Achieved!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }
}
