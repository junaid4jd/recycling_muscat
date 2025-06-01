import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/services/recyclability_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recycle_muscat_app_flutter/services/user_achievement_service.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool isScanning = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Barcode'),
        backgroundColor: AppColors.greenColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => cameraController.toggleTorch(),
            icon: const Icon(Icons.flash_on),
          ),
          IconButton(
            onPressed: () => cameraController.switchCamera(),
            icon: const Icon(Icons.camera_rear),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (BarcodeCapture capture) {
              if (!isScanning) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  setState(() {
                    isScanning = false;
                  });
                  _handleBarcodeDetected(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          // Overlay with scanning frame
          Container(
            decoration: ShapeDecoration(
              shape: _ScannerOverlayShape(),
            ),
          ),
          // Instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Position the barcode within the frame to scan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBarcodeDetected(String barcode) {
    // Get recyclability info based on barcode
    final recyclabilityInfo = RecyclabilityService.getRecyclabilityInfo(
        barcode);

    Navigator.of(context).pop();

    // Record the scan activity
    _recordScanActivity(barcode, recyclabilityInfo);

    // Show result dialog
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(
                  recyclabilityInfo['isRecyclable'] ? Icons.recycling : Icons
                      .delete,
                  color: recyclabilityInfo['isRecyclable']
                      ? Colors.green
                      : Colors.red,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(recyclabilityInfo['title'])),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    recyclabilityInfo['category'],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Barcode: $barcode',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  recyclabilityInfo['description'],
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                Text(
                  'Instructions:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                ...recyclabilityInfo['instructions'].map<Widget>((
                    instruction) =>
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            recyclabilityInfo['isRecyclable']
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: recyclabilityInfo['isRecyclable']
                                ? Colors.green
                                : Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(instruction)),
                        ],
                      ),
                    ),
                ).toList(),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() {
                    isScanning = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.greenColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Scan Another'),
              ),
            ],
          ),
    );
  }

  Future<void> _recordScanActivity(String barcode,
      Map<String, dynamic> recyclabilityInfo) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Determine item type from category
        String itemType = _getItemTypeFromCategory(
            recyclabilityInfo['category']);

        await FirebaseFirestore.instance.collection('user_scan_activities').add(
            {
              'userId': user.uid,
              'barcode': barcode,
              'itemName': recyclabilityInfo['title'],
              'itemType': itemType,
              'category': recyclabilityInfo['category'],
              'isRecyclable': recyclabilityInfo['isRecyclable'],
              'timestamp': FieldValue.serverTimestamp(),
              'createdAt': FieldValue.serverTimestamp(),
            });

        // If item is recyclable, also add to recycle activities
        if (recyclabilityInfo['isRecyclable']) {
          await FirebaseFirestore.instance
              .collection('user_recycle_activities')
              .add({
            'userId': user.uid,
            'barcode': barcode,
            'itemName': recyclabilityInfo['title'],
            'itemType': itemType,
            'category': recyclabilityInfo['category'],
            'timestamp': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }

        // Check for new achievements
        await _checkAchievements(user.uid);
      }
    } catch (e) {
      print('Error recording scan activity: $e');
    }
  }

  Future<void> _checkAchievements(String userId) async {
    try {
      // Get updated stats
      final scanActivities = await FirebaseFirestore.instance
          .collection('user_scan_activities')
          .where('userId', isEqualTo: userId)
          .get();

      final recycleActivities = await FirebaseFirestore.instance
          .collection('user_recycle_activities')
          .where('userId', isEqualTo: userId)
          .get();

      final totalScans = scanActivities.docs.length;
      final itemsRecycled = recycleActivities.docs.length;

      // Calculate CO2 saved
      double co2Saved = 0.0;
      for (var doc in recycleActivities.docs) {
        final data = doc.data();
        final itemType = data['itemType'] ?? 'unknown';
        switch (itemType.toLowerCase()) {
          case 'plastic':
            co2Saved += 0.8;
            break;
          case 'glass':
            co2Saved += 0.3;
            break;
          case 'metal':
            co2Saved += 2.1;
            break;
          case 'paper':
            co2Saved += 0.9;
            break;
          default:
            co2Saved += 0.5;
        }
      }

      // Calculate streak (simplified for now)
      int streak = await _calculateStreak(userId);

      // Check and unlock achievements
      await UserAchievementService.checkAndUnlockAchievements(
          userId, totalScans, itemsRecycled, co2Saved, streak);
    } catch (e) {
      print('Error checking achievements: $e');
    }
  }

  Future<int> _calculateStreak(String userId) async {
    try {
      final now = DateTime.now();
      int streak = 0;

      for (int i = 0; i < 30; i++) {
        final checkDate = now.subtract(Duration(days: i));
        final startOfDay = DateTime(
            checkDate.year, checkDate.month, checkDate.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        final dayActivities = await FirebaseFirestore.instance
            .collection('user_scan_activities')
            .where('userId', isEqualTo: userId)
            .where(
            'timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
            .get();

        if (dayActivities.docs.isNotEmpty) {
          streak++;
        } else if (i > 0) {
          break;
        }
      }

      return streak;
    } catch (e) {
      print('Error calculating streak: $e');
      return 0;
    }
  }

  String _getItemTypeFromCategory(String category) {
    final categoryLower = category.toLowerCase();
    if (categoryLower.contains('plastic')) return 'plastic';
    if (categoryLower.contains('glass')) return 'glass';
    if (categoryLower.contains('metal') || categoryLower.contains('aluminum') ||
        categoryLower.contains('steel')) return 'metal';
    if (categoryLower.contains('paper') || categoryLower.contains('cardboard'))
      return 'paper';
    return 'unknown';
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}

class _ScannerOverlayShape extends ShapeBorder {
  const _ScannerOverlayShape();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path path = Path()
      ..addRect(rect);
    Path holePath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: rect.center,
          width: 250,
          height: 250,
        ),
        const Radius.circular(12),
      ));
    return Path.combine(PathOperation.difference, path, holePath);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawPath(getOuterPath(rect), paint);

    // Draw corner brackets
    final bracketPaint = Paint()
      ..color = AppColors.greenColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final center = rect.center;
    final scanRect = Rect.fromCenter(
      center: center,
      width: 250,
      height: 250,
    );

    // Top-left corner
    canvas.drawLine(
      Offset(scanRect.left, scanRect.top + 20),
      Offset(scanRect.left, scanRect.top),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(scanRect.left, scanRect.top),
      Offset(scanRect.left + 20, scanRect.top),
      bracketPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(scanRect.right - 20, scanRect.top),
      Offset(scanRect.right, scanRect.top),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(scanRect.right, scanRect.top),
      Offset(scanRect.right, scanRect.top + 20),
      bracketPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(scanRect.left, scanRect.bottom - 20),
      Offset(scanRect.left, scanRect.bottom),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(scanRect.left, scanRect.bottom),
      Offset(scanRect.left + 20, scanRect.bottom),
      bracketPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(scanRect.right - 20, scanRect.bottom),
      Offset(scanRect.right, scanRect.bottom),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(scanRect.right, scanRect.bottom),
      Offset(scanRect.right, scanRect.bottom - 20),
      bracketPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => const _ScannerOverlayShape();
}
