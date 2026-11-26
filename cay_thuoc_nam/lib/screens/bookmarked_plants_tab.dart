import 'package:material_ui/material_ui.dart';

import '../models/plant_model.dart';
import '../services/bookmark_service.dart';
import '../services/plant_service.dart';
import '../widgets/file plant_card_item.dart';

class BookmarkedPlantsTab extends StatelessWidget {
  final PlantService service;
  const BookmarkedPlantsTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: BookmarkService.bookmarkedIds,
      builder: (context, ids, _) {
        if (ids.isEmpty) {
          return const Center(
            child: Text(
              'Bạn chưa lưu cây thuốc nào.\nNhấn biểu tượng trái tim ở trang chi tiết để lưu.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return FutureBuilder<List<Plant>>(
          future: service.getPlantsByIds(ids),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final plants = snapshot.data ?? [];
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: plants.length,
              itemBuilder: (context, index) =>
                  PlantCardItem(plant: plants[index]),
            );
          },
        );
      },
    );
  }
}
