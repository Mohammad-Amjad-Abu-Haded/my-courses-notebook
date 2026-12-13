import 'package:material_ui/material_ui.dart';

const courseColors = {
  '#1976D2': 'Blue',
  '#388E3C': 'Green',
  '#D32F2F': 'Red',
  '#F57C00': 'Orange',
  '#7B1FA2': 'Purple',
  '#00796B': 'Teal',
};

Color colorFromHex(String hex) {
  return Color(int.tryParse('FF${hex.replaceFirst('#', '')}', radix: 16) ?? 0xFF1976D2);
}
