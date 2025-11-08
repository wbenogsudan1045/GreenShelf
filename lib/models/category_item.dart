import 'package:flutter/material.dart';

class CategoryItem {
  final IconData icon;
  final String label;
  final Widget screen;

  const CategoryItem({
    required this.icon,
    required this.label,
    required this.screen,
  });
}
