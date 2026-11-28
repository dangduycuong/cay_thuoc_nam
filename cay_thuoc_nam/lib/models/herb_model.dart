import 'package:cloud_firestore/cloud_firestore.dart';

class CulinaryHerb {
  final String id;
  final int order;
  final String name;
  final String headline;
  final String slug;
  final String description;
  final String imageUrl;

  CulinaryHerb({
    required this.id,
    required this.order,
    required this.name,
    required this.headline,
    required this.slug,
    required this.description,
    required this.imageUrl,
  });

  factory CulinaryHerb.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CulinaryHerb(
      id: doc.id,
      order: data['order'] ?? 0,
      name: data['name'] ?? '',
      headline: data['headline'] ?? '',
      slug: data['slug'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['image_url'] ?? '',
    );
  }
}
