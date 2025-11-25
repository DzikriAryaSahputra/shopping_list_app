// File ini memisahkan logika "cara menyimpan" dari UI.
// Jika nanti ingin ganti ke SQLite atau Firebase, tinggal ubah file ini saja.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping_item.dart';

class DatabaseService {
  static const String _key = 'shopping_list_v2';

  // Mengambil data
  Future<List<ShoppingItem>> getItems() async {
    final prefs = await SharedPreferences.getInstance();
    String? itemsString = prefs.getString(_key);

    if (itemsString != null) {
      List<dynamic> itemsJson = jsonDecode(itemsString);
      return itemsJson.map((json) => ShoppingItem.fromJson(json)).toList();
    }
    return [];
  }

  // Menyimpan data
  Future<void> saveItems(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> itemsJson = items.map((item) => item.toJson()).toList();
    await prefs.setString(_key, jsonEncode(itemsJson));
  }
}