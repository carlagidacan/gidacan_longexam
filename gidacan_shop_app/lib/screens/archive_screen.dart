import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import '../widgets/custom_text.dart';
import 'item_detail_screen.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  late Future<List<Item>> _futureArchived;
  List<Item> _archived = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureArchived = _load();
  }

  Future<List<Item>> _load() async {
    final response = await ItemService().getAllItem();
    final all = response.map<Item>((e) => Item.fromJson(e)).toList();
    final archived = all.where((a) => !a.isActive).toList();
    setState(() => _archived = archived);
    return archived;
  }

  List<Item> get _filtered => _searchQuery.isEmpty
      ? _archived
      : _archived
          .where((a) => a.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              a.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  Future<void> _deleteItem(Item a) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to permanently delete this item "${a.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.delete),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          )
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ItemService().deleteItem(a.aid);
      setState(() => _archived.removeWhere((x) => x.aid == a.aid));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item deleted.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }

  Widget _item(Item item) {
    final preview = item.content.isNotEmpty ? item.content.first : '';
    return Card(
      elevation: 1,
      child: ListTile(
        leading: item.imageUrl.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  item.imageUrl,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                ),
              )
            : const Icon(Icons.image, size: 40, color: Colors.grey),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemDetailScreen(item: item),
          ),
        ),
        title: CustomText(
          text: item.title.isEmpty ? 'Untitled' : item.title,
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          maxLines: 1,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: TextStyle(fontSize: 12.sp)),
            if (preview.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp)),
              ),
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: const Text('Inactive', style: TextStyle(color: Colors.grey, fontSize: 11)),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteItem(item),
          tooltip: 'Delete (inactive only)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => setState(() => _futureArchived = _load()),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(bottom: 80.h),
          child: Column(
            children: [
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search archived items...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
              ),
              SizedBox(height: 12.h),
              FutureBuilder<List<Item>>(
                future: _futureArchived,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ));
                  }
                  if (snapshot.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('Failed to load archived items.'),
                    );
                  }
                  if (_filtered.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('No archived items.'),
                    );
                  }
                  return ListView.builder(
                    itemCount: _filtered.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (ctx, i) => _item(_filtered[i]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
