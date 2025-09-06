import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/item_model.dart';
import '../widgets/custom_text.dart';
import '../widgets/item_dialog.dart';
import '../services/item_service.dart';

class ItemDetailScreen extends StatefulWidget {
  final Item item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _currentItem;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  Future<void> _openEditDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AddEditItemDialog(
        item: _currentItem,
        onSaved: (updatedItem) {
          setState(() {
            _currentItem = updatedItem;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          text: "Item Detail",
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Item',
            onPressed: _openEditDialog,
          ),
          if (!_currentItem.isActive)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: 'Delete Item (inactive)',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Item'),
                    content: Text('Delete item "${_currentItem.title}"? This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(ctx, true),
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  try {
                    await ItemService().deleteItem(_currentItem.aid);
                    if (mounted) {
                      Navigator.pop(context, true);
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
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image section with full contain fit and dynamic height
            Hero(
              tag: 'item-image-${_currentItem.aid}',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = MediaQuery.of(context).size.width;
                  final targetHeight = width * 0.45; // reduced height for better proportion
                  return Container(
                    width: double.infinity,
                    height: targetHeight,
                    padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade300, width: 0.5),
                      ),
                    ),
                    child: Center(
                      child: _currentItem.imageUrl.isNotEmpty
                          ? ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: width * 0.9,
                                maxHeight: targetHeight - 16.h,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.network(
                                  _currentItem.imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey[200],
                                    child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              padding: EdgeInsets.all(12.w),
                              child: const Icon(Icons.image, size: 56, color: Colors.grey),
                            ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  CustomText(
                    text: _currentItem.title,
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  SizedBox(height: 8.h),

               
                  CustomText(
                    text: "By ${_currentItem.name}",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                  SizedBox(height: 12.h),

              
                  ..._currentItem.content.map(
                    (paragraph) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: CustomText(
                        text: paragraph,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),

              
                  SizedBox(height: 20.h),
                  CustomText(
                    text: _currentItem.isActive ? "Status: Active" : "Status: Inactive",
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: _currentItem.isActive ? Colors.green : Colors.red,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
