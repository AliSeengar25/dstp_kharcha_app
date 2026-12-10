import 'package:flutter/material.dart';

class ColorOption {
  final Color background;
  final Color foreground;
  final Color chart;

  const ColorOption(this.background, this.foreground, this.chart);
}

const List<ColorOption> colorOptions = [
  ColorOption(Color(0xFFFFF1D6), Color(0xFFB45309), Color(0xFFF59E0B)),
  ColorOption(Color(0xFFDBEAFE), Color(0xFF2563EB), Color(0xFF3B82F6)),
  ColorOption(Color(0xFFEDE4FF), Color(0xFF7C3AED), Color(0xFF8B5CF6)),
  ColorOption(Color(0xFFFCE7F3), Color(0xFFDB2777), Color(0xFFEC4899)),
  ColorOption(Color(0xFFFDE2E0), Color(0xFFDC2626), Color(0xFFEF4444)),
  ColorOption(Color(0xFFD5F3EE), Color(0xFF0D9488), Color(0xFF14B8A6)),
  ColorOption(Color(0xFFE4F0D0), Color(0xFF4D7C0F), Color(0xFF84CC16)),
  ColorOption(Color(0xFFE5E7EB), Color(0xFF6B7280), Color(0xFF9CA3AF)),
  ColorOption(Color(0xFFE0F2FE), Color(0xFF0369A1), Color(0xFF0EA5E9)),
];

const List<IconData> iconOptions = [
  Icons.restaurant,
  Icons.directions_car_outlined,
  Icons.receipt_long_outlined,
  Icons.shopping_bag_outlined,
  Icons.favorite_border,
  Icons.star_border,
  Icons.menu_book_outlined,
  Icons.more_horiz,
  Icons.label_outline,
  Icons.home_outlined,
  Icons.flight_outlined,
  Icons.pets,
  Icons.fitness_center,
  Icons.local_cafe_outlined,
  Icons.phone_android,
  Icons.card_giftcard,
];

class AppCategory {
  final String name;
  final int iconIndex;
  final int colorIndex;

  const AppCategory({
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
  });

  IconData get icon => iconOptions[iconIndex];
  Color get background => colorOptions[colorIndex].background;
  Color get foreground => colorOptions[colorIndex].foreground;
  Color get chart => colorOptions[colorIndex].chart;

  Map<String, dynamic> toMap() {
    return {'name': name, 'icon': iconIndex, 'color': colorIndex};
  }

  factory AppCategory.fromMap(Map<String, dynamic> map) {
    final icon = (map['icon'] as num).toInt();
    final color = (map['color'] as num).toInt();
    return AppCategory(
      name: map['name'] as String,
      iconIndex: icon >= 0 && icon < iconOptions.length ? icon : 8,
      colorIndex: color >= 0 && color < colorOptions.length ? color : 8,
    );
  }
}

const List<AppCategory> defaultCategories = [
  AppCategory(name: 'Food', iconIndex: 0, colorIndex: 0),
  AppCategory(name: 'Transport', iconIndex: 1, colorIndex: 1),
  AppCategory(name: 'Bills', iconIndex: 2, colorIndex: 2),
  AppCategory(name: 'Shopping', iconIndex: 3, colorIndex: 3),
  AppCategory(name: 'Health', iconIndex: 4, colorIndex: 4),
  AppCategory(name: 'Fun', iconIndex: 5, colorIndex: 5),
  AppCategory(name: 'Education', iconIndex: 6, colorIndex: 6),
  AppCategory(name: 'Other', iconIndex: 7, colorIndex: 7),
];
