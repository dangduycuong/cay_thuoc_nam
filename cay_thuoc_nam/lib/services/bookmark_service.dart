import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkService {
  static const _key = 'bookmarked_plant_ids';

  // ValueNotifier giúp tự động cập nhật giao diện khi danh sách yêu thích thay đổi
  static final ValueNotifier<List<String>> bookmarkedIds = ValueNotifier([]);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    bookmarkedIds.value = prefs.getStringList(_key) ?? [];
  }

  static bool isBookmarked(String plantId) {
    return bookmarkedIds.value.contains(plantId);
  }

  static Future<void> toggleBookmark(String plantId) async {
    final prefs = await SharedPreferences.getInstance();
    final currentList = List<String>.from(bookmarkedIds.value);

    if (currentList.contains(plantId)) {
      currentList.remove(plantId);
    } else {
      currentList.add(plantId);
    }

    await prefs.setStringList(_key, currentList);
    bookmarkedIds.value = currentList;
  }
}
