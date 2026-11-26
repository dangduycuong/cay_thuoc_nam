import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/plant_model.dart';
import '../screens/plant_detail_screen.dart';

class PlantCardItem extends StatelessWidget {
  final Plant plant;
  const PlantCardItem({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: plant.imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: plant.imageUrl,
                  httpHeaders: const {
                    'User-Agent': 'CayThuocNamApp/1.0 (Flutter Mobile App)',
                  },
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => _fallbackIcon(),
                )
              : _fallbackIcon(),
        ),
        title: Text(
          plant.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          plant.scientificName.isNotEmpty ? plant.scientificName : plant.family,
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: plant)),
        ),
      ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.green.shade50,
      child: const Icon(Icons.eco, color: Colors.green),
    );
  }
}
