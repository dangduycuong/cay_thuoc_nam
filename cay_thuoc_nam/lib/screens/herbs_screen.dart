import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/herb_model.dart';
import '../services/herb_service.dart';
import 'herb_detail_screen.dart';

class HerbsScreen extends StatefulWidget {
  const HerbsScreen({super.key});

  @override
  State<HerbsScreen> createState() => _HerbsScreenState();
}

class _HerbsScreenState extends State<HerbsScreen> {
  final HerbService _service = HerbService();
  final TextEditingController _searchCtrl = TextEditingController();
  List<CulinaryHerb> _allHerbs = [];
  String _query = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHerbs();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHerbs({bool forceRefresh = false}) async {
    try {
      final items = await _service.getAllHerbs(forceRefresh: forceRefresh);
      if (mounted) {
        setState(() {
          _allHerbs = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu rau thơm: $e')));
      }
    }
  }

  String _noAccent(String s) {
    const withDia =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutDia =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
    var res = s.toLowerCase();
    for (int i = 0; i < withDia.length; i++) {
      res = res.replaceAll(withDia[i], withoutDia[i]);
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _allHerbs.where((h) {
      if (_query.isEmpty) return true;
      final cleanQ = _noAccent(_query);
      return h.slug.contains(cleanQ) ||
          _noAccent(h.headline).contains(cleanQ) ||
          _noAccent(h.description).contains(cleanQ);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rau Thơm Chữa Bệnh'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Tìm rau thơm (VD: tia to, ngo ri, la lot)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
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
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              color: Colors.green,
              onRefresh: () => _loadHerbs(forceRefresh: true),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: item.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => _fallbackIcon(),
                              )
                            : _fallbackIcon(),
                      ),
                      title: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        item.headline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HerbDetailScreen(herb: item),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.green.shade50,
      child: const Icon(Icons.grass, color: Colors.green),
    );
  }
}
