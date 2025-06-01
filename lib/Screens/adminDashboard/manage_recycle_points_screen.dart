import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';

class ManageRecyclePointsScreen extends StatefulWidget {
  const ManageRecyclePointsScreen({super.key});

  @override
  State<ManageRecyclePointsScreen> createState() =>
      _ManageRecyclePointsScreenState();
}

class _ManageRecyclePointsScreenState extends State<ManageRecyclePointsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recycle Points'),
        backgroundColor: AppColors.greenColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _showAddPointDialog(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search recycle points...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // Points List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('recycle_points')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final points = snapshot.data?.docs ?? [];
                final filteredPoints = points.where((point) {
                  final pointData = point.data() as Map<String, dynamic>;
                  final name = pointData['name']?.toString().toLowerCase() ??
                      '';
                  final address = pointData['address']
                      ?.toString()
                      .toLowerCase() ?? '';
                  final type = pointData['type']?.toString().toLowerCase() ??
                      '';
                  return name.contains(_searchQuery) ||
                      address.contains(_searchQuery) ||
                      type.contains(_searchQuery);
                }).toList();

                if (filteredPoints.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No recycle points found'),
                        SizedBox(height: 8),
                        Text('Tap + to add new location'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredPoints.length,
                  itemBuilder: (context, index) {
                    final point = filteredPoints[index];
                    final pointData = point.data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getTypeColor(pointData['type']),
                          child: Icon(
                            _getTypeIcon(pointData['type']),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          pointData['name']?.toString() ?? 'No Name',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pointData['type']?.toString() ?? 'No Type'),
                            Text(
                              pointData['address']?.toString() ?? 'No Address',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  pointData['isActive'] == true
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: pointData['isActive'] == true
                                      ? Colors.green
                                      : Colors.red,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  pointData['isActive'] == true
                                      ? 'Active'
                                      : 'Inactive',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: pointData['isActive'] == true
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) =>
                          [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Row(
                                children: [
                                  Icon(
                                    pointData['isActive'] == true
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(pointData['isActive'] == true
                                      ? 'Deactivate'
                                      : 'Activate'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showEditPointDialog(point.id, pointData);
                            } else if (value == 'toggle') {
                              _togglePointStatus(
                                  point.id, pointData['isActive'],
                                  pointData['name']);
                            } else if (value == 'delete') {
                              _showDeleteDialog(point.id, pointData['name']);
                            }
                          },
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Details:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                _buildDetailRow('Hours',
                                    pointData['hours'] ?? 'Not specified'),
                                _buildDetailRow('Phone',
                                    pointData['phone'] ?? 'Not available'),
                                _buildDetailRow('Materials', _getMaterialsList(
                                    pointData['acceptedMaterials'])),
                                if (pointData['notes']
                                    ?.toString()
                                    .isNotEmpty == true)
                                  _buildDetailRow('Notes', pointData['notes']),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'recycling center':
        return Colors.green;
      case 'drop-off point':
        return Colors.blue;
      case 'collection point':
        return Colors.orange;
      case 'municipal':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'recycling center':
        return Icons.recycling;
      case 'drop-off point':
        return Icons.local_shipping;
      case 'collection point':
        return Icons.inventory;
      case 'municipal':
        return Icons.location_city;
      default:
        return Icons.place;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getMaterialsList(dynamic materials) {
    if (materials == null) return 'Not specified';
    if (materials is List) {
      return materials.join(', ');
    }
    return materials.toString();
  }

  void _showAddPointDialog() {
    _showPointDialog();
  }

  void _showEditPointDialog(String pointId, Map<String, dynamic> pointData) {
    _showPointDialog(pointId: pointId, existingData: pointData);
  }

  void _showPointDialog({String? pointId, Map<String, dynamic>? existingData}) {
    final nameController = TextEditingController(
        text: existingData?['name'] ?? '');
    final addressController = TextEditingController(
        text: existingData?['address'] ?? '');
    final phoneController = TextEditingController(
        text: existingData?['phone'] ?? '');
    final hoursController = TextEditingController(
        text: existingData?['hours'] ?? '');
    final notesController = TextEditingController(
        text: existingData?['notes'] ?? '');
    String selectedType = existingData?['type'] ?? 'Recycling Center';
    List<String> selectedMaterials = List<String>.from(
        existingData?['acceptedMaterials'] ?? []);
    bool isActive = existingData?['isActive'] ?? true;
    bool isLoading = false;

    final availableMaterials = [
      'Plastic',
      'Glass',
      'Paper',
      'Cardboard',
      'Metal',
      'Electronics',
      'Batteries'
    ];

    showDialog(
      context: context,
      builder: (context) =>
          StatefulBuilder(
            builder: (context, setState) =>
                AlertDialog(
                  title: Text(pointId == null
                      ? 'Add Recycle Point'
                      : 'Edit Recycle Point'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name *',
                            hintText: 'Enter location name',
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Recycling Center',
                                child: Text('Recycling Center')),
                            DropdownMenuItem(value: 'Drop-off Point',
                                child: Text('Drop-off Point')),
                            DropdownMenuItem(value: 'Collection Point',
                                child: Text('Collection Point')),
                            DropdownMenuItem(
                                value: 'Municipal', child: Text('Municipal')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedType = value ?? 'Recycling Center';
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: addressController,
                          decoration: const InputDecoration(
                            labelText: 'Address *',
                            hintText: 'Enter full address',
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            hintText: 'Enter contact number',
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: hoursController,
                          decoration: const InputDecoration(
                            labelText: 'Operating Hours',
                            hintText: 'e.g., Mon-Fri 8AM-5PM',
                          ),
                        ),
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Accepted Materials:',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: availableMaterials.map((material) {
                                return FilterChip(
                                  label: Text(material),
                                  selected: selectedMaterials.contains(
                                      material),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        selectedMaterials.add(material);
                                      } else {
                                        selectedMaterials.remove(material);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: notesController,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            hintText: 'Additional information',
                            alignLabelWithHint: true,
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: const Text('Active'),
                          subtitle: const Text(
                              'Is this location currently active?'),
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: isLoading ? null : () async {
                        if (nameController.text
                            .trim()
                            .isEmpty ||
                            addressController.text
                                .trim()
                                .isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Please fill required fields')),
                          );
                          return;
                        }

                        setState(() => isLoading = true);

                        try {
                          final data = {
                            'name': nameController.text.trim(),
                            'type': selectedType,
                            'address': addressController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'hours': hoursController.text.trim(),
                            'acceptedMaterials': selectedMaterials,
                            'notes': notesController.text.trim(),
                            'isActive': isActive,
                            'updatedAt': FieldValue.serverTimestamp(),
                          };

                          if (pointId == null) {
                            data['createdAt'] = FieldValue.serverTimestamp();
                            await FirebaseFirestore.instance
                                .collection('recycle_points')
                                .add(data);
                          } else {
                            await FirebaseFirestore.instance
                                .collection('recycle_points')
                                .doc(pointId)
                                .update(data);
                          }

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(pointId == null
                                  ? 'Recycle point added successfully'
                                  : 'Recycle point updated successfully'),
                            ),
                          );
                        } catch (e) {
                          setState(() => isLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenColor,
                        foregroundColor: Colors.white,
                      ),
                      child: isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ),
                      )
                          : Text(
                          pointId == null ? 'Add Point' : 'Update Point'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _togglePointStatus(String pointId, bool? currentStatus,
      String? name) async {
    try {
      await FirebaseFirestore.instance
          .collection('recycle_points')
          .doc(pointId)
          .update({
        'isActive': !(currentStatus ?? false),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${name ?? "Point"} ${!(currentStatus ?? false)
              ? "activated"
              : "deactivated"}'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    }
  }

  void _showDeleteDialog(String pointId, String? name) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Delete Recycle Point'),
            content: Text(
                'Are you sure you want to delete "${name ?? 'this point'}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await FirebaseFirestore.instance
                        .collection('recycle_points')
                        .doc(pointId)
                        .delete();

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Recycle point deleted successfully')),
                    );
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting point: $e')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }
}