import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models.dart';

/// "Mint Signal" design (see /theme). Keep identical in both apps.
abstract final class AppColors {
  static const primary = Color(0xFF11786C);
  static const primaryDark = Color(0xFF0B5A51);
  static const ink = Color(0xFF12332E);
  static const muted = Color(0xFF5E7C75);
  static const background = Color(0xFFF2F8F5);
  static const surface = Colors.white;
  static const mintTint = Color(0xFFE2F0EA);
  static const border = Color(0xFFCFE5DD);
  static const danger = Color(0xFFB42318);
  static const dangerTint = Color(0xFFFFE0D6);
  static const destination = Color(0xFFF29D0B);
  static const highlight = Color(0xFFFCE8B2);
  static const network = Color(0xFFA9CFC3);
}

/// Kept for older call sites.
const brandColor = AppColors.primary;

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.primaryDark,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.border,
    error: AppColors.danger,
  );
  final text = GoogleFonts.plusJakartaSansTextTheme().apply(
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const buttonSize = Size(48, 52);
  final buttonText = text.labelLarge?.copyWith(
    fontWeight: FontWeight.w700,
    fontSize: 15,
  );
  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 22,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.primary,
      titleTextStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      subtitleTextStyle: text.bodySmall?.copyWith(color: AppColors.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: buttonSize,
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        minimumSize: buttonSize,
        side: const BorderSide(color: AppColors.border),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: buttonText,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.muted),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(color: AppColors.muted),
      prefixIconColor: AppColors.muted,
      border: field(AppColors.border),
      enabledBorder: field(AppColors.border),
      focusedBorder: field(AppColors.primary, 1.6),
      errorBorder: field(AppColors.danger),
      focusedErrorBorder: field(AppColors.danger, 1.6),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.mintTint,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.muted,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
  );
}

/// Section colours from the design: a strong colour for pins and icons, and
/// a soft tint for backgrounds.
typedef SectionPalette = ({String color, Color tint, String icon});

const _known = <String, SectionPalette>{
  'lecture rooms': (color: '#11786C', tint: Color(0xFFD5ECE5), icon: 'school'),
  'examination halls': (
    color: '#B7860B',
    tint: Color(0xFFFCE8B2),
    icon: 'exam',
  ),
  "teachers' offices": (
    color: '#3E9C7F',
    tint: Color(0xFFCDEBDF),
    icon: 'person',
  ),
  'labs': (color: '#C8613A', tint: Color(0xFFFFD9C9), icon: 'science'),
  'facilities': (color: '#5B6FB5', tint: Color(0xFFDCE1F5), icon: 'facility'),
};

const _extra = <SectionPalette>[
  (color: '#8A5AA8', tint: Color(0xFFEBDDF3), icon: 'place'),
  (color: '#2F7FA3', tint: Color(0xFFD6EBF4), icon: 'place'),
  (color: '#9A6B3F', tint: Color(0xFFF1E2D2), icon: 'place'),
];

/// Colour and icon given to a new section, by name or by position.
({String color, String icon}) sectionStyle(String name, int index) {
  final p = _known[name.trim().toLowerCase()] ?? _extra[index % _extra.length];
  return (color: p.color, icon: p.icon);
}

Color _hex(String hex) {
  final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return value == null ? AppColors.primary : Color(0xFF000000 | value);
}

/// Known section names always use the design's colours, whatever is stored.
Color sectionColor(Section? section) {
  if (section == null) return AppColors.primary;
  final known = _known[section.name.trim().toLowerCase()];
  return _hex(known?.color ?? section.color);
}

Color sectionTint(Section? section) {
  final known = _known[section?.name.trim().toLowerCase()];
  return known?.tint ?? Color.lerp(sectionColor(section), Colors.white, 0.82)!;
}

IconData sectionIcon(Section? section) {
  final known = _known[section?.name.trim().toLowerCase()];
  return switch (known?.icon ?? section?.icon) {
    'school' => Icons.menu_book_rounded,
    'exam' => Icons.edit_note_rounded,
    'person' => Icons.sentiment_satisfied_alt_rounded,
    'science' => Icons.science_rounded,
    'facility' => Icons.local_cafe_rounded,
    _ => Icons.place_rounded,
  };
}

/// The rounded icon square used for a section in lists.
class SectionBadge extends StatelessWidget {
  const SectionBadge({super.key, required this.section, this.size = 40});

  final Section? section;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: sectionTint(section),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Icon(
      sectionIcon(section),
      size: size * 0.52,
      color: sectionColor(section),
    ),
  );
}
