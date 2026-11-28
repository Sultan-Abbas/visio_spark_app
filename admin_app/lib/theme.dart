import 'package:flutter/material.dart';

import 'models.dart';

/// Shared visual style. The User App must use the same values.
const brandColor = Color(0xFF16365C);

ThemeData buildTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: brandColor),
  appBarTheme: const AppBarTheme(
    backgroundColor: brandColor,
    foregroundColor: Colors.white,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);

/// Colour and icon given to a new section, by name or by position.
({String color, String icon}) sectionStyle(String name, int index) {
  const known = {
    'Lecture Rooms': (color: '#1E88E5', icon: 'school'),
    'Examination Halls': (color: '#8E24AA', icon: 'exam'),
    "Teachers' Offices": (color: '#EF6C00', icon: 'person'),
    'Labs': (color: '#2E7D32', icon: 'science'),
    'Facilities': (color: '#00838F', icon: 'facility'),
  };
  const extra = ['#C62828', '#6D4C41', '#3949AB', '#AD1457', '#546E7A'];
  return known[name] ?? (color: extra[index % extra.length], icon: 'place');
}

Color sectionColor(Section? section) {
  final hex = section?.color.replaceFirst('#', '') ?? '';
  final value = int.tryParse(hex, radix: 16);
  return value == null ? brandColor : Color(0xFF000000 | value);
}

IconData sectionIcon(Section? section) => switch (section?.icon) {
  'school' => Icons.school,
  'exam' => Icons.assignment,
  'person' => Icons.person,
  'science' => Icons.science,
  'facility' => Icons.local_cafe,
  _ => Icons.place,
};
