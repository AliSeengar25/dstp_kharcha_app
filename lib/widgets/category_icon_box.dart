import 'package:flutter/material.dart';

import '../models/category.dart';

class CategoryIconBox extends StatelessWidget {
  final AppCategory category;
  final double size;

  const CategoryIconBox({super.key, required this.category, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: category.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(category.icon, size: size * 0.45, color: category.foreground),
    );
  }
}
