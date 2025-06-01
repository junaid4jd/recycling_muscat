import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';

class ManageLearningMaterialsScreen extends StatefulWidget {
  const ManageLearningMaterialsScreen({super.key});

  @override
  State<ManageLearningMaterialsScreen> createState() =>
      _ManageLearningMaterialsScreenState();
}

class _ManageLearningMaterialsScreenState
    extends State<ManageLearningMaterialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Materials'),
        backgroundColor: AppColors.greenColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _showAddMaterialDialog(),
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
                hintText: 'Search learning materials...',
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

          // Materials List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('learning_materials')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final materials = snapshot.data?.docs ?? [];
                final filteredMaterials = materials.where((material) {
                  final materialData = material.data() as Map<String, dynamic>;
                  final title = materialData['title']
                      ?.toString()
                      .toLowerCase() ?? '';
                  final category = materialData['category']
                      ?.toString()
                      .toLowerCase() ?? '';
                  return title.contains(_searchQuery) ||
                      category.contains(_searchQuery);
                }).toList();

                if (filteredMaterials.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.library_books, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No learning materials found'),
                        SizedBox(height: 8),
                        Text('Tap + to add new material'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredMaterials.length,
                  itemBuilder: (context, index) {
                    final material = filteredMaterials[index];
                    final materialData = material.data() as Map<String,
                        dynamic>;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getCategoryColor(
                              materialData['category']),
                          child: Icon(
                            _getCategoryIcon(materialData['category']),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          materialData['title']?.toString() ?? 'No Title',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(materialData['category']?.toString() ??
                                'No Category'),
                            Text(
                              '${materialData['readTime'] ??
                                  '5'} min read • ${_formatDate(
                                  materialData['createdAt'])}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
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
                              _showEditMaterialDialog(
                                  material.id, materialData);
                            } else if (value == 'delete') {
                              _showDeleteDialog(
                                  material.id, materialData['title']);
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
                                  'Content Preview:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _getContentPreview(materialData['content']),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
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

  Color _getCategoryColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'recycling':
        return Colors.green;
      case 'composting':
        return Colors.brown;
      case 'zero waste':
        return Colors.blue;
      case 'tips':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'recycling':
        return Icons.recycling;
      case 'composting':
        return Icons.compost;
      case 'zero waste':
        return Icons.eco;
      case 'tips':
        return Icons.lightbulb;
      default:
        return Icons.article;
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Unknown';
    if (timestamp is Timestamp) {
      final date = timestamp.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Unknown';
  }

  String _getContentPreview(String? content) {
    if (content == null || content.isEmpty) return 'No content available';
    // Remove HTML tags for preview
    final preview = content.replaceAll(RegExp(r'<[^>]*>'), '');
    return preview.length > 150 ? '${preview.substring(0, 150)}...' : preview;
  }

  void _showAddMaterialDialog() {
    _showMaterialDialog();
  }

  void _showEditMaterialDialog(String materialId,
      Map<String, dynamic> materialData) {
    _showMaterialDialog(materialId: materialId, existingData: materialData);
  }

  void _showMaterialDialog(
      {String? materialId, Map<String, dynamic>? existingData}) {
    final titleController = TextEditingController(
        text: existingData?['title'] ?? '');
    final categoryController = TextEditingController(
        text: existingData?['category'] ?? '');
    final readTimeController = TextEditingController(
        text: existingData?['readTime']?.toString() ?? '5');
    final contentController = TextEditingController(
        text: existingData?['content'] ?? '');
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) =>
          StatefulBuilder(
            builder: (context, setState) =>
                AlertDialog(
                  title: Text(materialId == null
                      ? 'Add Learning Material'
                      : 'Edit Learning Material'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText: 'Enter material title',
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: existingData?['category'],
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'Recycling', child: Text('Recycling')),
                            DropdownMenuItem(
                                value: 'Composting', child: Text('Composting')),
                            DropdownMenuItem(
                                value: 'Zero Waste', child: Text('Zero Waste')),
                            DropdownMenuItem(
                                value: 'Tips', child: Text('Tips')),
                          ],
                          onChanged: (value) {
                            categoryController.text = value ?? '';
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: readTimeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Read Time (minutes)',
                            hintText: 'e.g., 5',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: contentController,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Content',
                            hintText: 'Enter the material content (HTML supported)',
                            alignLabelWithHint: true,
                          ),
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
                        if (titleController.text
                            .trim()
                            .isEmpty ||
                            categoryController.text
                                .trim()
                                .isEmpty ||
                            contentController.text
                                .trim()
                                .isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text(
                                'Please fill all required fields')),
                          );
                          return;
                        }

                        setState(() => isLoading = true);

                        try {
                          final data = {
                            'title': titleController.text.trim(),
                            'category': categoryController.text.trim(),
                            'readTime': int.tryParse(
                                readTimeController.text.trim()) ?? 5,
                            'content': contentController.text.trim(),
                            'updatedAt': FieldValue.serverTimestamp(),
                          };

                          if (materialId == null) {
                            data['createdAt'] = FieldValue.serverTimestamp();
                            await FirebaseFirestore.instance
                                .collection('learning_materials')
                                .add(data);
                          } else {
                            await FirebaseFirestore.instance
                                .collection('learning_materials')
                                .doc(materialId)
                                .update(data);
                          }

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(materialId == null
                                  ? 'Material added successfully'
                                  : 'Material updated successfully'),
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
                          : Text(materialId == null
                          ? 'Add Material'
                          : 'Update Material'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _showDeleteDialog(String materialId, String? title) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Delete Material'),
            content: Text('Are you sure you want to delete "${title ??
                'this material'}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await FirebaseFirestore.instance
                        .collection('learning_materials')
                        .doc(materialId)
                        .delete();

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Material deleted successfully')),
                    );
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting material: $e')),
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