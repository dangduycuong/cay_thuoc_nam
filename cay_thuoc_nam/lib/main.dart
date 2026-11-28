import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'services/bookmark_service.dart';
import 'services/font_size_service.dart';
import 'screens/main_navigation_screen.dart'; // <-- Kiểm tra dòng import này

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  await BookmarkService.init();
  await FontSizeService.init();

  runApp(const MedicinalPlantsApp());
}

class MedicinalPlantsApp extends StatelessWidget {
  const MedicinalPlantsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cây Thuốc Nam',
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      home: const MainNavigationScreen(), // <-- Phải trỏ vào MainNavigationScreen()
    );
  }
}
