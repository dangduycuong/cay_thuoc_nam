import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plant_model.dart';
import '../services/plant_service.dart';
import '../widgets/file plant_card_item.dart';

class AllPlantsPaginatedTab extends StatefulWidget {
  final PlantService service;
  const AllPlantsPaginatedTab({super.key, required this.service});

  @override
  State<AllPlantsPaginatedTab> createState() => _AllPlantsPaginatedTabState();
}

class _AllPlantsPaginatedTabState extends State<AllPlantsPaginatedTab>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final List<Plant> _plants = [];
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadMorePlants();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 150 && !_isLoading && _hasMore) {
      _loadMorePlants();
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _plants.clear();
      _lastDocument = null;
      _hasMore = true;
    });
    await _loadMorePlants(forceRefresh: true);
  }

  Future<void> _loadMorePlants({bool forceRefresh = false}) async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      final result = await widget.service.getAllPlantsPaginated(
        lastDoc: _lastDocument,
        limit: 20,
        forceRefresh: forceRefresh,
      );

      if (mounted) {
        setState(() {
          _plants.addAll(result.plants);
          _lastDocument = result.lastDocument;
          _hasMore = result.hasMore;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_plants.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          color: Colors.green.shade50,
          child: Text(
            'Đang hiển thị ${_plants.length} dược liệu ${_hasMore ? "(cuộn xuống để tải thêm)" : "(đã tải tất cả)"}',
            style: TextStyle(fontSize: 12, color: Colors.green.shade800),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: Colors.green,
            onRefresh: _handleRefresh,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: _plants.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _plants.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : OutlinedButton(
                              onPressed: () => _loadMorePlants(),
                              child: const Text('Tải thêm 20 dược liệu'),
                            ),
                    ),
                  );
                }
                return PlantCardItem(plant: _plants[index]);
              },
            ),
          ),
        ),
      ],
    );
  }
}
