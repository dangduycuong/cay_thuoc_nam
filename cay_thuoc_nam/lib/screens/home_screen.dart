import 'dart:async';

import 'package:cay_thuoc_nam/screens/about_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../models/plant_model.dart';
import '../services/plant_service.dart';
import '../widgets/file plant_card_item.dart';
import 'essential_plants_tab.dart';
import 'all_plants_tab.dart';
import 'bookmarked_plants_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlantService _service = PlantService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  // Danh sách các nhóm bệnh lý
  final List<String> _categories = const [
    'Tất cả',
    'Cảm cúm & Hô hấp',
    'Xương khớp & Phong thấp',
    'Tiêu hóa & Dạ dày',
    'Thanh nhiệt & Mụn nhọt',
    'Gan & Tiết niệu',
    'An thần & Bổ dưỡng',
    'Phụ khoa & Cầm máu',
  ];

  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  List<Plant> _filteredPlants = [];
  bool _isLoadingFilter = false;

  bool get _isFilteringMode =>
      _searchQuery.trim().isNotEmpty || _selectedCategory != 'Tất cả';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    setState(() {
      _searchQuery = val;
      if (val.trim().isNotEmpty) {
        _selectedCategory = 'Tất cả'; // Reset bộ lọc nhóm khi gõ tìm kiếm
      }
    });

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (val.trim().isEmpty) {
      setState(() {
        _filteredPlants = [];
        _isLoadingFilter = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _executeSearch(val);
    });
  }

  Future<void> _executeSearch(String keyword) async {
    if (keyword.trim().isEmpty) return;
    setState(() => _isLoadingFilter = true);

    final results = await _service.searchPlants(keyword);
    if (mounted) {
      setState(() {
        _filteredPlants = results;
        _isLoadingFilter = false;
      });
    }
  }

  Future<void> _onCategorySelected(String category) async {
    if (_selectedCategory == category) return;

    _debounce?.cancel();
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedCategory = category;
      _isLoadingFilter = category != 'Tất cả';
      _filteredPlants = [];
    });

    if (category != 'Tất cả') {
      final results = await _service.getPlantsByCategory(category);
      if (mounted) {
        setState(() {
          _filteredPlants = results;
          _isLoadingFilter = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tra Cứu Cây Thuốc Nam'),
          actions: [
            IconButton(
              tooltip: 'Giới thiệu & Nguồn tài liệu',
              icon: const Icon(Icons.info_outline),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(_isFilteringMode ? 105 : 150),
            child: Column(
              children: [
                // 1. Ô tìm kiếm
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText:
                          'Nhập tên cây hoặc công dụng (VD: bach bo, ho)...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _debounce?.cancel();
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: _onSearchChanged,
                    onSubmitted: (val) {
                      _debounce?.cancel();
                      _executeSearch(val);
                    },
                  ),
                ),

                // 2. Thanh lọc theo nhóm bệnh lý (ChoiceChips cuộn ngang)
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        selectedColor: Colors.green.shade600,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                        onSelected: (_) => _onCategorySelected(cat),
                      );
                    },
                  ),
                ),

                // 3. Thanh 3 Tab chính (ẩn đi khi đang lọc hoặc tìm kiếm)
                if (!_isFilteringMode)
                  const TabBar(
                    tabs: [
                      Tab(text: '70 Cây Tiêu Biểu'),
                      Tab(text: 'Toàn Bộ'),
                      Tab(text: 'Đã Lưu'),
                    ],
                  ),
              ],
            ),
          ),
        ),
        body: _isFilteringMode
            ? _buildFilteredResultView()
            : TabBarView(
                children: [
                  EssentialPlantsTab(service: _service),
                  AllPlantsPaginatedTab(service: _service),
                  BookmarkedPlantsTab(service: _service),
                ],
              ),
      ),
    );
  }

  Widget _buildFilteredResultView() {
    if (_isLoadingFilter) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_filteredPlants.isEmpty) {
      return const Center(child: Text('Không tìm thấy dược liệu phù hợp.'));
    }
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          color: Colors.green.shade50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedCategory != 'Tất cả'
                    ? 'Nhóm "$_selectedCategory": ${_filteredPlants.length} cây'
                    : 'Kết quả tìm kiếm: ${_filteredPlants.length} cây',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade900,
                ),
              ),
              if (_selectedCategory != 'Tất cả')
                GestureDetector(
                  onTap: () => _onCategorySelected('Tất cả'),
                  child: Text(
                    'Xóa lọc',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _filteredPlants.length,
            itemBuilder: (context, index) =>
                PlantCardItem(plant: _filteredPlants[index]),
          ),
        ),
      ],
    );
  }
}
