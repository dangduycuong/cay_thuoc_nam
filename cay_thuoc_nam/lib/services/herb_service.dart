import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/herb_model.dart';

class HerbService {
  final CollectionReference _herbsRef = FirebaseFirestore.instance.collection(
    'culinary_herbs',
  );

  Future<List<CulinaryHerb>> getAllHerbs({bool forceRefresh = false}) async {
    final options = GetOptions(
      source: forceRefresh ? Source.serverAndCache : Source.cache,
    );

    QuerySnapshot snapshot;
    try {
      snapshot = await _herbsRef.orderBy('order').get(options);
      if (snapshot.docs.isEmpty) {
        snapshot = await _herbsRef
            .orderBy('order')
            .get(const GetOptions(source: Source.serverAndCache));
      }
    } catch (_) {
      snapshot = await _herbsRef.orderBy('order').get();
    }

    return snapshot.docs.map((doc) => CulinaryHerb.fromFirestore(doc)).toList();
  }
}
