import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models.dart';

/// "Mint Signal" design (see /theme). Keep identical in both apps.
///
/// Brand colours are the same in light and dark mode. The others follow the
/// current mode, which the app's builder sets with [AppColors.useDark].
abstract final class AppColors {
  static bool _dark = false;

  /// Whether the dark palette is in use.
  static bool get isDark => _dark;

  static void useDark(bool dark) => _dark = dark;

  // Brand colours: identical in both modes.
  static const primary = Color(0xFF11786C);
  static const primaryDark = Color(0xFF0B5A51);
  static const danger = Color(0xFFD64535);
  static const destination = Color(0xFFF29D0B);

  // Mode colours.
  static Color get ink =>
      _dark ? const Color(0xFFE3F1EC) : const Color(0xFF12332E);
  static Color get muted =>
      _dark ? const Color(0xFF94B3AB) : const Color(0xFF5E7C75);
  static Color get background =>
      _dark ? const Color(0xFF0D1917) : const Color(0xFFF2F8F5);
  static Color get surface => _dark ? const Color(0xFF162624) : Colors.white;
  static Color get mintTint =>
      _dark ? const Color(0xFF1D3934) : const Color(0xFFE2F0EA);
  static Color get border =>
      _dark ? const Color(0xFF2B433E) : const Color(0xFFCFE5DD);
  static Color get dangerTint =>
      _dark ? const Color(0xFF47231F) : const Color(0xFFFFE0D6);
  static Color get highlight =>
      _dark ? const Color(0xFF5A4A1E) : const Color(0xFFFCE8B2);
  static Color get network =>
      _dark ? const Color(0xFF3F6B61) : const Color(0xFFA9CFC3);

  /// Teal text and links: brighter in dark mode so they stay readable.
  static Color get accent => _dark ? const Color(0xFF4CC3B1) : primary;
}

/// Kept for older call sites.
const brandColor = AppColors.primary;

ThemeData buildTheme([Brightness brightness = Brightness.light]) {
  AppColors.useDark(brightness == Brightness.dark);
  final scheme = ColorScheme.fromSeed(
    brightness: brightness,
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
  final base = brightness == Brightness.dark
      ? ThemeData.dark().textTheme
      : ThemeData.light().textTheme;
  final text = GoogleFonts.plusJakartaSansTextTheme(base)
      .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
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
    brightness: brightness,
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
      iconColor: AppColors.accent,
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
        foregroundColor: AppColors.accent,
        minimumSize: buttonSize,
        side: BorderSide(color: AppColors.border),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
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
      labelStyle: TextStyle(color: AppColors.muted),
      floatingLabelStyle: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(color: AppColors.muted),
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
    bottomSheetTheme: BottomSheetThemeData(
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
    dividerTheme: DividerThemeData(color: AppColors.border),
    progressIndicatorTheme: ProgressIndicatorThemeData(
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
  if (AppColors.isDark) {
    return Color.lerp(sectionColor(section), AppColors.surface, 0.72)!;
  }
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
