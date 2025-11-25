// File ini khusus untuk mendefinisikan bentuk data

class ShoppingItem {
  String id;
  String name;
  String quantity;
  String category;
  bool isBought;
  DateTime createdAt;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.category,
    this.isBought = false,
    required this.createdAt,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      category: json['category'],
      isBought: json['isBought'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'category': category,
      'isBought': isBought,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}