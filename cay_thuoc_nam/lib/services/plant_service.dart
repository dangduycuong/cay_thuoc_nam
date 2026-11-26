import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plant_model.dart';

class PlantPageResult {
  final List<Plant> plants;
  final DocumentSnapshot? lastDocument;
  final bool hasMore;

  PlantPageResult({
    required this.plants,
    this.lastDocument,
    required this.hasMore,
  });
}

class PlantService {
  final CollectionReference _plantsRef = FirebaseFirestore.instance.collection(
    'medicinal_plants',
  );

  // 1. Lấy danh sách 70 cây tiêu biểu (có tùy chọn ép tải mới từ server)
  Future<List<Plant>> getEssentialPlants({bool forceRefresh = false}) async {
    final options = GetOptions(
      source: forceRefresh ? Source.serverAndCache : Source.cache,
    );
    QuerySnapshot snapshot;
    try {
      snapshot = await _plantsRef
          .where('is_essential_70', isEqualTo: true)
          .get(options);
      if (snapshot.docs.isEmpty) {
        snapshot = await _plantsRef
            .where('is_essential_70', isEqualTo: true)
            .get(const GetOptions(source: Source.serverAndCache));
      }
    } catch (_) {
      snapshot = await _plantsRef
          .where('is_essential_70', isEqualTo: true)
          .get();
    }

    final plants = snapshot.docs
        .map((doc) => Plant.fromFirestore(doc))
        .toList();
    plants.sort((a, b) => a.name.compareTo(b.name));
    return plants;
  }

  // 2. Phân trang Toàn Bộ Dược Liệu (tải đúng 20 cây mỗi lần)
  Future<PlantPageResult> getAllPlantsPaginated({
    DocumentSnapshot? lastDoc,
    int limit = 20,
    bool forceRefresh = false,
  }) async {
    Query query = _plantsRef.orderBy('name').limit(limit);
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }

    final options = GetOptions(
      source: forceRefresh ? Source.server : Source.serverAndCache,
    );
    final snapshot = await query.get(options);
    final plants = snapshot.docs
        .map((doc) => Plant.fromFirestore(doc))
        .toList();

    return PlantPageResult(
      plants: plants,
      lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : lastDoc,
      hasMore: snapshot.docs.length == limit,
    );
  }

  // 3. Tìm kiếm không dấu chuẩn xác
  Future<List<Plant>> searchPlants(String keyword) async {
    final cleanKeyword = _removeDiacritics(keyword.trim().toLowerCase());
    if (cleanKeyword.isEmpty) return [];

    final slugQuery = await _plantsRef
        .where('slug', isGreaterThanOrEqualTo: cleanKeyword)
        .where('slug', isLessThanOrEqualTo: '$cleanKeyword\uf8ff')
        .limit(25)
        .get();

    final firstWord = cleanKeyword.split(' ').first;
    final tagQuery = await _plantsRef
        .where('search_keywords', arrayContains: firstWord)
        .limit(25)
        .get();

    final Map<String, Plant> uniqueMap = {};
    for (var doc in slugQuery.docs) {
      uniqueMap[doc.id] = Plant.fromFirestore(doc);
    }
    for (var doc in tagQuery.docs) {
      final plant = Plant.fromFirestore(doc);
      final fullSearchText = _removeDiacritics(
        '${plant.name} ${plant.otherNames.join(" ")} ${plant.functionsIndications}'
            .toLowerCase(),
      );
      if (fullSearchText.contains(cleanKeyword)) {
        uniqueMap[doc.id] = plant;
      }
    }

    return uniqueMap.values.toList();
  }

  // 4. Lọc dược liệu theo nhóm bệnh lý / công dụng
  Future<List<Plant>> getPlantsByCategory(String category) async {
    final snapshot = await _plantsRef
        .where('categories', arrayContains: category)
        .limit(50)
        .get();
    final plants = snapshot.docs
        .map((doc) => Plant.fromFirestore(doc))
        .toList();
    plants.sort((a, b) => a.name.compareTo(b.name));
    return plants;
  }

  Future<List<Plant>> getPlantsByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final List<Plant> result = [];
    for (var i = 0; i < ids.length; i += 10) {
      final chunk = ids.sublist(i, i + 10 > ids.length ? ids.length : i + 10);
      final snapshot = await _plantsRef
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      result.addAll(snapshot.docs.map((doc) => Plant.fromFirestore(doc)));
    }
    return result;
  }

  String _removeDiacritics(String str) {
    const withDia =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDia =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    for (int i = 0; i < withDia.length; i++) {
      str = str.replaceAll(withDia[i], withoutDia[i]);
    }
    return str;
  }
}
