import 'package:flutter/material.dart';

class ItemCategory {
  final int? id;
  final String name;
  final IconData? icon;

  const ItemCategory({this.id, required this.name, this.icon});

  /// Picks an icon from the category name (the backend only stores names).
  static IconData iconFor(String name) {
    final n = name.toLowerCase();
    if (n.contains('phone') ||
        n.contains('laptop') ||
        n.contains('electronic') ||
        n.contains('calculator')) {
      return Icons.devices_outlined;
    }
    if (n.contains('card') || n.contains('id') || n.contains('document')) {
      return Icons.badge_outlined;
    }
    if (n.contains('wallet')) return Icons.account_balance_wallet_outlined;
    if (n.contains('bottle')) return Icons.water_drop_outlined;
    if (n.contains('key')) return Icons.vpn_key_outlined;
    if (n.contains('book')) return Icons.menu_book_outlined;
    if (n.contains('bag')) return Icons.backpack_outlined;
    if (n.contains('cloth')) return Icons.checkroom_outlined;
    return Icons.category_outlined;
  }

  static const List<ItemCategory> defaultCategories = [
    ItemCategory(id: null, name: 'All'),
    ItemCategory(id: 1, name: 'Electronics', icon: Icons.devices_outlined),
    ItemCategory(id: 2, name: 'Cards & IDs', icon: Icons.badge_outlined),
    ItemCategory(id: 3, name: 'Bottles', icon: Icons.water_drop_outlined),
    ItemCategory(id: 4, name: 'Keys', icon: Icons.vpn_key_outlined),
    ItemCategory(id: 5, name: 'Books', icon: Icons.menu_book_outlined),
    ItemCategory(id: 6, name: 'Bags', icon: Icons.backpack_outlined),
  ];
}
