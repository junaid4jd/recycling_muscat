import 'package:flutter/material.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/Screens/home/pages/waste/barcode_scanner_screen.dart';
import 'package:recycle_muscat_app_flutter/services/recyclability_service.dart';

class WasteSortingScreen extends StatelessWidget {
  const WasteSortingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waste Sorting'),
        leading: const BackButton(),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.help_outline),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Search Bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search material or product',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Scan Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BarcodeScannerScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.camera_alt, color: Colors.white, size: 20,),
                  label: Text('Scan Item', style: TextStyle(fontSize: 15),),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Demo section with sample barcodes
              Text(
                'Try these sample barcodes:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),

              // Sample barcode cards
              Row(
                children: [
                  Expanded(
                    child: _buildSampleBarcodeCard(
                      context,
                      '123456789012',
                      'Plastic Bottle',
                      Icons.local_drink,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSampleBarcodeCard(
                      context,
                      '345678901234',
                      'Glass Jar',
                      Icons.local_bar,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildSampleBarcodeCard(
                      context,
                      '567890123456',
                      'Aluminum Can',
                      Icons.sports_bar,
                      Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSampleBarcodeCard(
                      context,
                      '789012345678',
                      'Styrofoam',
                      Icons.delete,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Info Card
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'Plastic Bottle',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '#Type 1 PET',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Recycle Icon
                      Center(
                        child: Column(
                          children: [
                            Image.asset('assets/images/waste.png', height: 96,),
                            SizedBox(height: 8),
                            Text(
                              'Recyclable',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Place in recycling bin',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),

                      Divider(color: Colors.grey.shade200,),
                      const SizedBox(height: 20),
                      // Recycling Instructions
                      const Text(
                        'Recycling Instructions:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      const InstructionItem(text: 'Empty and rinse container'),
                      const SizedBox(height: 5),
                      const InstructionItem(
                          text: 'Remove cap and label if possible'),
                      const SizedBox(height: 5),
                      const InstructionItem(text: 'Crush to save space'),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSampleBarcodeCard(BuildContext context,
      String barcode,
      String itemName,
      IconData icon,
      Color color,) {
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showRecyclabilityInfo(context, barcode),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                itemName,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                barcode,
                style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecyclabilityInfo(BuildContext context, String barcode) {
    final recyclabilityInfo = RecyclabilityService.getRecyclabilityInfo(
        barcode);

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(
                  recyclabilityInfo['isRecyclable']
                      ? Icons.recycling
                      : Icons.delete,
                  color:
                      recyclabilityInfo['isRecyclable']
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
                    horizontal: 8,
                    vertical: 4,
                  ),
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
                ...recyclabilityInfo['instructions']
                    .map<Widget>(
                      (instruction) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              recyclabilityInfo['isRecyclable']
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color:
                                  recyclabilityInfo['isRecyclable']
                                      ? Colors.green
                                      : Colors.red,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(instruction)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BarcodeScannerScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.greenColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Scan Item'),
              ),
            ],
          ),
    );
  }
}

class InstructionItem extends StatelessWidget {
  final String text;
  const InstructionItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check, color: Colors.green, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
