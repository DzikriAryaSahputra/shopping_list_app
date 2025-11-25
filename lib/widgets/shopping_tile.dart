import 'package:flutter/material.dart';
import '../models/shopping_item.dart';

class ShoppingTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ShoppingTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  IconData _getIconByCategory(String category) {
    switch (category) {
      case 'Makanan': return Icons.restaurant_menu;
      case 'Minuman': return Icons.local_cafe;
      case 'Kebersihan': return Icons.cleaning_services;
      case 'Elektronik': return Icons.devices;
      case 'Obat': return Icons.medication;
      default: return Icons.shopping_bag;
    }
  }

  Color _getColorByCategory(String category) {
    switch (category) {
      case 'Makanan': return Colors.orange;
      case 'Minuman': return Colors.blue;
      case 'Kebersihan': return Colors.green;
      case 'Elektronik': return Colors.purple;
      case 'Obat': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorByCategory(item.category);

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: Colors.red.shade700),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.isBought ? Colors.grey.shade200 : Colors.transparent,
          ),
          boxShadow: item.isBought
              ? []
              : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: item.isBought ? Colors.grey.shade100 : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getIconByCategory(item.category),
              color: item.isBought ? Colors.grey : color,
            ),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              decoration: item.isBought ? TextDecoration.lineThrough : null,
              color: item.isBought ? Colors.grey : Colors.black87,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Text(
                  item.quantity,
                  style: TextStyle(
                    color: item.isBought ? Colors.grey : Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 4, height: 4,
                  decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(
                  item.category,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          trailing: Checkbox(
            value: item.isBought,
            onChanged: (_) => onToggle(),
            activeColor: Colors.green,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onTap: onEdit,
        ),
      ),
    );
  }
}