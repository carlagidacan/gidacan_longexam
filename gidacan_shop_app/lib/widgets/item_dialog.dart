import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/item_service.dart';
import '../models/item_model.dart';
import '../utils/loading.dart';

class AddEditItemDialog extends StatefulWidget {
	final Item? item;
	final void Function(Item newOrUpdatedItem)? onSaved;
	const AddEditItemDialog({Key? key, this.item, this.onSaved}) : super(key: key);

	@override
	State<AddEditItemDialog> createState() => _AddEditItemDialogState();
}

class _AddEditItemDialogState extends State<AddEditItemDialog> {
	late TextEditingController titleController;
	late TextEditingController authorController;
	late TextEditingController contentController;
	late TextEditingController imageController;
	late bool isActive;
	bool isSaving = false;
	final formKey = GlobalKey<FormState>();

	@override
	void initState() {
		super.initState();
		titleController = TextEditingController(text: widget.item?.title ?? '');
		authorController = TextEditingController(text: widget.item?.name ?? '');
		contentController = TextEditingController(
			text: widget.item?.content.join('\n') ?? '',
		);
		imageController = TextEditingController(text: widget.item?.imageUrl ?? '');
		isActive = widget.item?.isActive ?? true;
	}

	@override
	void dispose() {
		titleController.dispose();
		authorController.dispose();
		contentController.dispose();
		imageController.dispose();
		super.dispose();
	}

	List<String> _toList(String raw) {
		return raw
				.split(RegExp(r'[\n,]'))
				.map((s) => s.trim())
				.where((s) => s.isNotEmpty)
				.toList();
	}

	Future<void> save() async {
		if (isSaving) return;
		if (!formKey.currentState!.validate()) return;
		setState(() => isSaving = true);

		// Show loading overlay
		LoadingOverlay.show(
			context,
			message: widget.item == null ? 'Adding item...' : 'Updating item...'
		);

		try {
			final payload = {
				'title': titleController.text.trim(),
				'name': authorController.text.trim(),
				'content': _toList(contentController.text),
				'isActive': isActive,
				'imageUrl': imageController.text.trim(),
			};
			Map res;
			Item newOrUpdated;
			if (widget.item == null) {
				res = await ItemService().createItem(payload);
				final created = (res['article'] ?? res['item'] ?? res);
				newOrUpdated = Item.fromJson(created);
			} else {
				final itemId = widget.item?.aid ?? '';
				res = await ItemService().updateItem(itemId, payload);
				final updated = (res['article'] ?? res['item'] ?? res);
				newOrUpdated = Item.fromJson(updated);
			}

			// Hide loading overlay
			if (mounted) LoadingOverlay.hide(context);

			if (widget.onSaved != null) widget.onSaved!(newOrUpdated);
			if (mounted) Navigator.of(context).pop();
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text(widget.item == null ? 'Item added.' : 'Item updated.')),
				);
			}
		} catch (e) {
			// Hide loading overlay in case of error
			if (mounted) LoadingOverlay.hide(context);
			
			setState(() => isSaving = false);
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Failed to save item: $e')),
				);
			}
		}
	}

	@override
	Widget build(BuildContext context) {
		return AlertDialog(
			title: Text(widget.item == null ? 'Add Item' : 'Edit Item'),
			content: Form(
				key: formKey,
				child: SingleChildScrollView(
					child: Column(
						mainAxisSize: MainAxisSize.min,
						children: [
							TextFormField(
								controller: titleController,
								textInputAction: TextInputAction.next,
								decoration: const InputDecoration(
									labelText: 'Title',
									border: OutlineInputBorder(),
								),
								validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
							),
							SizedBox(height: 12.h),
							TextFormField(
								controller: authorController,
								textInputAction: TextInputAction.next,
								decoration: const InputDecoration(
									labelText: 'Author / Name',
									border: OutlineInputBorder(),
								),
								validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
							),
							SizedBox(height: 12.h),
							TextFormField(
								controller: contentController,
								minLines: 3,
								maxLines: 6,
								decoration: const InputDecoration(
									labelText: 'Content (one item per line or comma-separated)',
									border: OutlineInputBorder(),
									alignLabelWithHint: true,
								),
							validator: (v) {
									final items = v == null
											? []
											: v.trim().split(RegExp(r'[\n,]')).where((s) => s.trim().isNotEmpty).toList();
									return items.isEmpty ? 'At least one content item' : null;
								},
							),
						SizedBox(height: 12.h),
						TextFormField(
							controller: imageController,
							textInputAction: TextInputAction.next,
							decoration: const InputDecoration(
								labelText: 'Image URL (optional)',
								border: OutlineInputBorder(),
							),
							validator: (v) {
								final val = v?.trim() ?? '';
								if (val.isEmpty) return null;
								final parsed = Uri.tryParse(val);
								final ok = parsed != null && parsed.hasScheme && parsed.host.isNotEmpty;
								return ok ? null : 'Invalid URL';
							},
						),
							SizedBox(height: 8.h),
							SwitchListTile.adaptive(
								contentPadding: EdgeInsets.zero,
								title: const Text('Active'),
								value: isActive,
								onChanged: (val) => setState(() => isActive = val),
							),
						],
					),
				),
			),
			actions: [
				TextButton(
					onPressed: isSaving ? null : () => Navigator.of(context).pop(),
					child: const Text('Cancel'),
				),
				ElevatedButton.icon(
					onPressed: isSaving ? null : save,
					icon: const Icon(Icons.save),
					label: Text(widget.item == null ? 'Save' : 'Update'),
				),
			],
		);
	}
}
