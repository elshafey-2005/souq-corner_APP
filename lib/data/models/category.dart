import 'package:flutter/material.dart';

enum Category {
  food('Food', Icons.restaurant, Colors.orange),
  crafts('Crafts', Icons.brush, Colors.purple),
  clothes('Clothes', Icons.checkroom, Colors.blue),
  furniture('Furniture', Icons.chair, Colors.brown),
  electronics('Electronics', Icons.devices, Colors.teal),
  other('Other', Icons.category, Colors.grey);

  final String label;
  final IconData icon;
  final Color color;

  const Category(this.label, this.icon, this.color);

  static Category fromString(String value) {
    final lowerValue = value.toLowerCase();
    
    // Mapping DummyJSON categories to our enhanced enum
    if (lowerValue.contains('food') || lowerValue.contains('groceries')) {
      return Category.food;
    }
    if (lowerValue.contains('craft') || lowerValue.contains('jewelry') || 
        lowerValue.contains('decoration') || lowerValue.contains('fragrances') || 
        lowerValue.contains('skincare')) {
      return Category.crafts;
    }
    if (lowerValue.contains('cloth') || lowerValue.contains('shirt') || 
        lowerValue.contains('dress') || lowerValue.contains('shoe') || 
        lowerValue.contains('bag') || lowerValue.contains('sunglasses')) {
      return Category.clothes;
    }
    if (lowerValue.contains('furniture') || lowerValue.contains('lighting') || 
        lowerValue.contains('home-decoration')) {
      return Category.furniture;
    }
    if (lowerValue.contains('electronics') || lowerValue.contains('smartphone') || 
        lowerValue.contains('laptop') || lowerValue.contains('watch')) {
      return Category.electronics;
    }
    
    return Category.values.firstWhere(
      (e) => e.label.toLowerCase() == lowerValue,
      orElse: () => Category.other,
    );
  }
}
