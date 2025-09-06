import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/item_model.dart';
import '../services/item_service.dart';
import '../widgets/custom_text.dart';
import '../widgets/item_dialog.dart';
import 'item_detail_screen.dart';

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  late Future<List<Item>> _futureItems;
  List<Item> _allItems = [];
  List<Item> _filteredItems = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureItems = _getAllItems();
  }

  Future<List<Item>> _getAllItems() async {
    final response = await ItemService().getAllItem();
    final items =
      response.map<Item>((e) => Item.fromJson(e)).where((a) => a.isActive).toList();
    setState(() {
      _allItems = items;
      _filteredItems = items;
    });
    return items;
  }

  void _filterItems() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredItems = _allItems;
      } else {
        _filteredItems = _allItems
            .where((item) =>
                item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                item.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _openAddItemDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AddEditItemDialog(
        onSaved: (newItem) {
          setState(() {
            _allItems.insert(0, newItem);
            _filterItems();
          });
        },
      ),
    );
  }

  Widget _statusChip(bool active) {
    return Chip(
      label: Text(active ? 'Active' : 'Inactive'),
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: active ? Colors.green : Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar here, handled by HomeScreen
      floatingActionButton: FloatingActionButton.extended(
  onPressed: _openAddItemDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search items...',
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _filterItems();
                  });
                },
              ),
            ),
            SizedBox(height: 16.h),
            FutureBuilder<List<Item>>(
              future: _futureItems,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return SizedBox(
                    height: ScreenUtil().screenHeight * 0.6,
                    child: const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CustomText(
                          text: 'Error loading items...',
                        ),
                      ),
                    ),
                  );
                }

                if (_filteredItems.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.only(top: 20.h),
                    child: const Center(
                      child: CustomText(
                        text: 'No items to display...',
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  shrinkWrap: true,
                  itemCount: _filteredItems.length,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final item = _filteredItems[index];
                    final preview = item.content.isNotEmpty
                        ? item.content.first
                        : '';
                    return Card(
                      elevation: 1,
                      color: Theme.of(context).cardColor,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ItemDetailScreen(item: item),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ScreenUtil().setWidth(15),
                            vertical: ScreenUtil().setHeight(15),
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.imageUrl.isNotEmpty)
                                Hero(
                                  tag: 'item-image-${item.aid}',
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item.imageUrl,
                                      width: 72.w,
                                      height: 72.w,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 72.w,
                                        height: 72.w,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.broken_image, size: 28, color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  width: 72.w,
                                  height: 72.w,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.image, color: Colors.grey),
                                ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            text: item.title.isEmpty
                                                ? 'Untitled'
                                                : item.title,
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.bold,
                                            maxLines: 2,
                                          ),
                                        ),
                                        _statusChip(item.isActive),
                                      ],
                                    ),
                              SizedBox(height: 4.h),
                              CustomText(
                                text: item.name,
                                fontSize: 13.sp,
                              ),
                              if (preview.isNotEmpty) ...[
                                SizedBox(height: 6.h),
                                CustomText(
                                  text: preview,
                                  fontSize: 12.sp,
                                  maxLines: 2,
                                ),
                              ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
