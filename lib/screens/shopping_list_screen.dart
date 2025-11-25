import 'package:flutter/material.dart';
import '../models/shopping_item.dart';
import '../services/database_service.dart';
import '../widgets/summary_card.dart';
import '../widgets/shopping_tile.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<ShoppingItem> _items = [];
  final List<String> _categories = ['Makanan', 'Minuman', 'Kebersihan', 'Elektronik', 'Obat', 'Lainnya'];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await _dbService.getItems();
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  void _saveItems() {
    _dbService.saveItems(_items);
  }

  void _handleAddItem(String name, String quantity, String category) {
    setState(() {
      _items.add(ShoppingItem(
        id: DateTime.now().toString(),
        name: name,
        quantity: quantity,
        category: category,
        createdAt: DateTime.now(),
      ));
    });
    _saveItems();
  }

  void _handleUpdateItem(int index, String name, String quantity, String category) {
    setState(() {
      _items[index].name = name;
      _items[index].quantity = quantity;
      _items[index].category = category;
    });
    _saveItems();
  }

  void _handleDeleteItem(int index) {
    // Simpan item sementara untuk fitur Undo
    final deletedItem = _items[index];

    setState(() {
      _items.removeAt(index);
    });
    _saveItems();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedItem.name} dihapus'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _items.insert(index, deletedItem);
            });
            _saveItems();
          },
        ),
      ),
    );
  }

  void _handleToggleStatus(int index) {
    setState(() {
      _items[index].isBought = !_items[index].isBought;
    });
    _saveItems();
  }

  // Dialog Form
  void _showFormDialog({int? index}) {
    final isEdit = index != null;
    final nameController = TextEditingController(text: isEdit ? _items[index].name : '');
    final quantityController = TextEditingController(text: isEdit ? _items[index].quantity : '');
    String selectedCategory = isEdit ? _items[index].category : _categories[0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20, right: 20, top: 20
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEdit ? 'Edit Belanjaan' : 'Tambah Belanjaan',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Barang',
                  prefixIcon: const Icon(Icons.shopping_bag_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: quantityController,
                      decoration: InputDecoration(
                        labelText: 'Jumlah',
                        prefixIcon: const Icon(Icons.numbers),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16)
                      ),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 14)))).toList(),
                      onChanged: (val) => selectedCategory = val!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty && quantityController.text.isNotEmpty) {
                    if (isEdit) {
                      _handleUpdateItem(index, nameController.text, quantityController.text, selectedCategory);
                    } else {
                      _handleAddItem(nameController.text, quantityController.text, selectedCategory);
                    }
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah ke Daftar'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalBought = _items.where((item) => item.isBought).length;
    int totalPending = _items.length - totalBought;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Shopping List', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: () {}, // Bisa ditambah fitur sort/clear all
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // HEADER SUMMARY
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                SummaryCard(
                  title: 'Harus Dibeli',
                  count: totalPending,
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                  backgroundColor: Colors.orange.shade50,
                ),
                const SizedBox(width: 16),
                SummaryCard(
                  title: 'Selesai',
                  count: totalBought,
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                  backgroundColor: Colors.green.shade50,
                ),
              ],
            ),
          ),

          // LIST ITEMS
          Expanded(
            child: _items.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text('Belum ada belanjaan', style: TextStyle(color: Colors.grey[400])),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return ShoppingTile(
                  item: _items[index],
                  onToggle: () => _handleToggleStatus(index),
                  onDelete: () => _handleDeleteItem(index),
                  onEdit: () => _showFormDialog(index: index),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}