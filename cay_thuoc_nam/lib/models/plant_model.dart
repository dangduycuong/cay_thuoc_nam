import 'package:cloud_firestore/cloud_firestore.dart';

class Plant {
  final String id;
  final String name;
  final List<String> otherNames;
  final String scientificName;
  final String family;
  final bool isEssential70;
  final String partUsed;
  final String propertiesMeridians;
  final String functionsIndications;
  final String dosage;
  final String contraindications;
  final String imageUrl;

  Plant({
    required this.id,
    required this.name,
    required this.otherNames,
    required this.scientificName,
    required this.family,
    required this.isEssential70,
    required this.partUsed,
    required this.propertiesMeridians,
    required this.functionsIndications,
    required this.dosage,
    required this.contraindications,
    required this.imageUrl,
  });

  factory Plant.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Plant(
      id: doc.id,
      name: data['name'] ?? '',
      otherNames: List<String>.from(data['other_names'] ?? []),
      scientificName: data['scientific_name'] ?? '',
      family: data['family'] ?? '',
      isEssential70: data['is_essential_70'] ?? false,
      partUsed: data['part_used'] ?? '',
      propertiesMeridians: data['properties_meridians'] ?? '',
      functionsIndications: data['functions_indications'] ?? '',
      dosage: data['dosage'] ?? '',
      contraindications: data['contraindications'] ?? '',
      imageUrl: data['image_url'] ?? '',
    );
  }
}
