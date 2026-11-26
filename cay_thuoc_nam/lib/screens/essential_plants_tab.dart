import 'package:material_ui/material_ui.dart';

import '../models/plant_model.dart';
import '../services/plant_service.dart';
import '../widgets/file plant_card_item.dart';

class EssentialPlantsTab extends StatefulWidget {
  final PlantService service;
  const EssentialPlantsTab({super.key, required this.service});

  @override
  State<EssentialPlantsTab> createState() => _EssentialPlantsTabState();
}

class _EssentialPlantsTabState extends State<EssentialPlantsTab>
    with AutomaticKeepAliveClientMixin {
  late Future<List<Plant>> _futurePlants;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _futurePlants = widget.service.getEssentialPlants();
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _futurePlants = widget.service.getEssentialPlants(forceRefresh: true);
    });
    await _futurePlants;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<Plant>>(
      future: _futurePlants,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        final plants = snapshot.data ?? [];
        return RefreshIndicator(
          color: Colors.green,
          onRefresh: _handleRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            itemCount: plants.length,
            itemBuilder: (context, index) =>
                PlantCardItem(plant: plants[index]),
          ),
        );
      },
    );
  }
}
