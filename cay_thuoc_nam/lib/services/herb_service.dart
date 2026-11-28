import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/herb_model.dart';

class HerbService {
  final CollectionReference _herbsRef = FirebaseFirestore.instance.collection(
    'culinary_herbs',
  );

  Future<List<CulinaryHerb>> getAllHerbs() async {
    final snapshot = await _herbsRef.orderBy('order').get();
    return snapshot.docs.map((doc) => CulinaryHerb.fromFirestore(doc)).toList();
  }
}
