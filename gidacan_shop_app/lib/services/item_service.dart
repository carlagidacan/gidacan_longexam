import '../constrants.dart';
import 'dart:convert';
import 'package:http/http.dart';

class ItemService {
  List listData = [];

  Future<List> getAllItem() async {
    final url = '$host/api/items'; 
  print('Fetching items from $url');

    Response response = await get(Uri.parse(url));
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Decoded data: $data');
  return data is List ? data : (data['items'] ?? data['articles'] ?? []);
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  Future<Map> createItem(dynamic item) async {
    final response = await post(
      Uri.parse('$host/api/items'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
  body: jsonEncode(item),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to create item: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<Map> updateItem(String id, dynamic item) async {
    final response = await put(
      Uri.parse('$host/api/items/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
  body: jsonEncode(item),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to update item: ${response.statusCode} ${response.body}',
      );
    }
  }

  // Delete an item (used only for inactive / archived items)
  Future<void> deleteItem(String id) async {
    final response = await delete(
      Uri.parse('$host/api/items/$id'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete item: ${response.statusCode} ${response.body}');
    }
  }
}