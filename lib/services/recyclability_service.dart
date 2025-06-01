class RecyclabilityService {
  static final Map<String, Map<String, dynamic>> _recyclabilityDatabase = {
    // Plastic containers (barcodes starting with 1-2)
    '123456789012': {
      'title': 'Plastic Water Bottle',
      'category': 'PET Plastic (#1)',
      'isRecyclable': true,
      'description': 'This PET plastic bottle is highly recyclable.',
      'instructions': [
        'Empty completely and rinse',
        'Remove cap and label if possible',
        'Crush to save space',
        'Place in plastic recycling bin',
      ],
      'icon': 'plastic_bottle',
    },
    '234567890123': {
      'title': 'Yogurt Container',
      'category': 'PP Plastic (#5)',
      'isRecyclable': true,
      'description': 'Polypropylene containers are recyclable in most areas.',
      'instructions': [
        'Clean out food residue',
        'Remove foil seal completely',
        'Place in plastic recycling bin',
      ],
      'icon': 'plastic_container',
    },

    // Glass containers (barcodes starting with 3-4)
    '345678901234': {
      'title': 'Glass Jar',
      'category': 'Clear Glass',
      'isRecyclable': true,
      'description': 'Glass containers are infinitely recyclable.',
      'instructions': [
        'Empty and rinse container',
        'Remove metal lids (recycle separately)',
        'Leave labels on (removed during processing)',
        'Place in glass recycling bin',
      ],
      'icon': 'glass_jar',
    },
    '456789012345': {
      'title': 'Beer Bottle',
      'category': 'Brown Glass',
      'isRecyclable': true,
      'description': 'Glass bottles are highly recyclable.',
      'instructions': [
        'Empty completely',
        'Remove caps (recycle separately)',
        'No need to remove labels',
        'Place in glass recycling bin',
      ],
      'icon': 'glass_bottle',
    },

    // Metal cans (barcodes starting with 5-6)
    '567890123456': {
      'title': 'Aluminum Can',
      'category': 'Aluminum',
      'isRecyclable': true,
      'description': 'Aluminum cans are valuable and highly recyclable.',
      'instructions': [
        'Empty completely',
        'Rinse if sticky',
        'Keep tabs attached',
        'Place in metal recycling bin',
      ],
      'icon': 'aluminum_can',
    },
    '678901234567': {
      'title': 'Tin Can',
      'category': 'Steel/Tin',
      'isRecyclable': true,
      'description': 'Steel and tin cans are magnetic and easily recyclable.',
      'instructions': [
        'Empty and rinse',
        'Remove paper labels',
        'Leave sharp edges (processed safely)',
        'Place in metal recycling bin',
      ],
      'icon': 'tin_can',
    },

    // Non-recyclable items (barcodes starting with 7-8)
    '789012345678': {
      'title': 'Styrofoam Container',
      'category': 'Expanded Polystyrene',
      'isRecyclable': false,
      'description': 'Styrofoam is not recyclable in most municipal programs.',
      'instructions': [
        'Clean food residue if possible',
        'Place in general waste bin',
        'Consider reusing for storage',
        'Look for specialty recycling programs',
      ],
      'icon': 'styrofoam',
    },
    '890123456789': {
      'title': 'Chip Bag',
      'category': 'Multi-layer Plastic',
      'isRecyclable': false,
      'description': 'Multi-layer packaging is not recyclable curbside.',
      'instructions': [
        'Empty completely',
        'Place in general waste bin',
        'Check for store drop-off programs',
        'Consider reducing use of such packaging',
      ],
      'icon': 'chip_bag',
    },
  };

  static Map<String, dynamic> getRecyclabilityInfo(String barcode) {
    // First check exact barcode match
    if (_recyclabilityDatabase.containsKey(barcode)) {
      return _recyclabilityDatabase[barcode]!;
    }

    // Fallback to pattern-based matching for demo purposes
    if (barcode.startsWith('1') || barcode.startsWith('2')) {
      return {
        'title': 'Plastic Container',
        'category': 'Mixed Plastic',
        'isRecyclable': true,
        'description': 'This plastic container appears to be recyclable.',
        'instructions': [
          'Empty and rinse container',
          'Remove cap and label if possible',
          'Check recycling number on bottom',
          'Place in plastic recycling bin',
        ],
        'icon': 'plastic_container',
      };
    } else if (barcode.startsWith('3') || barcode.startsWith('4')) {
      return {
        'title': 'Glass Container',
        'category': 'Glass',
        'isRecyclable': true,
        'description': 'Glass containers are highly recyclable.',
        'instructions': [
          'Empty and rinse container',
          'Remove metal lids',
          'Place in glass recycling bin',
          'Do not break glass',
        ],
        'icon': 'glass_container',
      };
    } else if (barcode.startsWith('5') || barcode.startsWith('6')) {
      return {
        'title': 'Metal Container',
        'category': 'Metal',
        'isRecyclable': true,
        'description': 'Metal containers are recyclable and valuable.',
        'instructions': [
          'Empty completely',
          'Rinse if needed',
          'Keep label on',
          'Place in metal recycling',
        ],
        'icon': 'metal_can',
      };
    } else if (barcode.startsWith('7') || barcode.startsWith('8')) {
      return {
        'title': 'Non-Recyclable Item',
        'category': 'Mixed Materials',
        'isRecyclable': false,
        'description': 'This item cannot be recycled in regular bins.',
        'instructions': [
          'Place in general waste bin',
          'Consider alternative disposal methods',
          'Check for special collection programs',
          'Reduce use when possible',
        ],
        'icon': 'general_waste',
      };
    } else {
      return {
        'title': 'Unknown Item',
        'category': 'Unknown',
        'isRecyclable': true,
        'description': 'Product information not found. Check packaging for recycling symbols.',
        'instructions': [
          'Look for recycling symbols on packaging',
          'When in doubt, place in recycling',
          'Remove any non-recyclable parts',
          'Clean container before recycling',
        ],
        'icon': 'unknown',
      };
    }
  }

  static List<Map<String, dynamic>> getRecyclabilityTips() {
    return [
      {
        'title': 'Clean Before Recycling',
        'description': 'Rinse containers to remove food residue.',
        'icon': 'wash',
      },
      {
        'title': 'Check Local Guidelines',
        'description': 'Recycling rules vary by location.',
        'icon': 'location',
      },
      {
        'title': 'Remove Caps and Lids',
        'description': 'Separate different materials when possible.',
        'icon': 'separate',
      },
      {
        'title': 'When in Doubt, Throw Out',
        'description': 'Contamination can ruin entire batches.',
        'icon': 'doubt',
      },
    ];
  }
}