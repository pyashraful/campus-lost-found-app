import 'package:flutter/material.dart';

class ItemCategory {
  final int? id;
  final String name;
  final IconData? icon;

  const ItemCategory({
    this.id,
    required this.name,
    this.icon,
  });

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
