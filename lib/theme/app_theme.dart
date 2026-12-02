import 'package:flutter/material.dart';

/// App-specific colours that Material's [ColorScheme] has no slot for.
/// Read with `Theme.of(context).extension<AppColorExtension>()`.
@immutable
class AppColorExtension extends ThemeExtension<AppColorExtension> {
  const AppColorExtension({
    required this.container,
    required this.card,
    required this.textHigh,
    required this.textMuted,
    required this.line,
    required this.primarySoft,
    required this.highlight,
  });

  /// Tonal fill: navigation bar, tiles, the background of segmented choices.
  final Color? container;

  /// Cards and grouped lists (white in light mode).
  final Color? card;

  /// Headings and emphasised text.
  final Color? textHigh;

  /// Secondary text: timestamps, counts, hints.
  final Color? textMuted;

  /// Soft dividers and card borders.
  final Color? line;

  /// Selected tab, chip and segment fill.
  final Color? primarySoft;

  /// Background behind a highlighted verse.
  final Color? highlight;

  @override
  AppColorExtension copyWith({
    Color? container,
    Color? card,
    Color? textHigh,
    Color? textMuted,
    Color? line,
    Color? primarySoft,
    Color? highlight,
  }) {
    return AppColorExtension(
      container: container ?? this.container,
      card: card ?? this.card,
      textHigh: textHigh ?? this.textHigh,
      textMuted: textMuted ?? this.textMuted,
      line: line ?? this.line,
      primarySoft: primarySoft ?? this.primarySoft,
      highlight: highlight ?? this.highlight,
    );
  }

  @override
  AppColorExtension lerp(ThemeExtension<AppColorExtension>? other, double t) {
    if (other is! AppColorExtension) {
      return this;
    }
    return AppColorExtension(
      container: Color.lerp(container, other.container, t),
      card: Color.lerp(card, other.card, t),
      textHigh: Color.lerp(textHigh, other.textHigh, t),
      textMuted: Color.lerp(textMuted, other.textMuted, t),
      line: Color.lerp(line, other.line, t),
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t),
      highlight: Color.lerp(highlight, other.highlight, t),
    );
  }
}

/// The v2 "Calm" palette: one forest green, soft mint surfaces, no
/// decoration. See docs/color-guide.md.
class AppColors {
  // Light theme
  static const Color background = Color(0xFFF0F6EC);
  static const Color container = Color(0xFFE2EDDD);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFD3DFCE);
  static const Color text = Color(0xFF14261A);
  static const Color textMedium = Color(0xFF3E5143);
  static const Color textMuted = Color(0xFF586B5D);
  static const Color textHigh = Color(0xFF1E6B3B);
  static const Color accent = Color(0xFF1E6B3B);
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color accentSoft = Color(0xFFCFE6D2);
  static const Color highlight = Color(0xFFFFE7A0);

  // Dark theme. The background is lifted from the mockup's near-black
  // (#0F1C14) to a deep forest green, and the surfaces above it with it.
  static const Color dbackground = Color(0xFF15281C);
  static const Color dcontainer = Color(0xFF243B2D);
  static const Color dcard = Color(0xFF1C3224);
  static const Color dline = Color(0xFF335040);
  static const Color dtext = Color(0xFFE8F0E6);
  static const Color dtextMedium = Color(0xFFBCCABD);
  static const Color dtextMuted = Color(0xFF97A99A);
  static const Color dtextHigh = Color(0xFF7FD08F);
  static const Color daccent = Color(0xFF7FD08F);
  static const Color donAccent = Color(0xFF06200E);
  static const Color daccentSoft = Color(0xFF24543A);
  static const Color dhighlight = Color(0xFF6A5A14);

  /// Delete actions and error text (same red as the themes' error colour).
  static const Color destructive = Color(0xFFF44336);

  /// Fill of a delete button in a confirmation dialog, light and dark:
  /// deep enough that its white label stays readable (about 5.6:1).
  static const Color destructiveFill = Color(0xFFC62828);
}

/// Builds one theme from a palette, so light and dark set exactly the same
/// components. Every colour a component uses is set here: Material's
/// defaults (teal secondaries, black dividers) never show.
ThemeData _buildTheme({
  required Brightness brightness,
  required Color background,
  required Color container,
  required Color card,
  required Color line,
  required Color text,
  required Color textMedium,
  required Color textMuted,
  required Color textHigh,
  required Color accent,
  required Color onAccent,
  required Color accentSoft,
  required Color highlight,
}) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    primaryContainer: accentSoft,
    onPrimaryContainer: text,
    secondary: accent,
    onSecondary: onAccent,
    secondaryContainer: accentSoft,
    onSecondaryContainer: text,
    tertiary: accent,
    onTertiary: onAccent,
    tertiaryContainer: accentSoft,
    onTertiaryContainer: text,
    error: Colors.red,
    onError: Colors.white,
    surface: background,
    onSurface: text,
    onSurfaceVariant: textMedium,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: card,
    surfaceContainerLow: card,
    surfaceContainer: container,
    surfaceContainerHigh: card,
    surfaceContainerHighest: container,
    outline: textMuted,
    outlineVariant: line,
    inverseSurface: text,
    onInverseSurface: background,
    inversePrimary: accentSoft,
  );

  WidgetStateProperty<Color?> selected(Color on, Color off) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? on : off,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    dividerColor: line,
    dividerTheme: DividerThemeData(color: line, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: card,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: card,
        foregroundColor: textHigh,
        surfaceTintColor: Colors.transparent,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: textHigh),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        side: BorderSide(color: line, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: onAccent,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: text),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      selectedColor: accentSoft,
      checkmarkColor: text,
      labelStyle: TextStyle(color: text),
      side: BorderSide(color: line, width: 1.5),
      surfaceTintColor: Colors.transparent,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: selected(accentSoft, Colors.transparent),
        foregroundColor: selected(text, textMedium),
        side: WidgetStatePropertyAll(BorderSide(color: line, width: 1.5)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: selected(onAccent, textMuted),
      trackColor: selected(accent, container),
      trackOutlineColor: selected(accent, textMuted),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: selected(accent, Colors.transparent),
      checkColor: WidgetStatePropertyAll(onAccent),
      side: BorderSide(color: textMuted, width: 2),
    ),
    radioTheme: RadioThemeData(fillColor: selected(accent, textMuted)),
    sliderTheme: SliderThemeData(
      activeTrackColor: accent,
      inactiveTrackColor: accentSoft,
      thumbColor: accent,
      overlayColor: accent.withValues(alpha: 0.12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: accentSoft,
      circularTrackColor: accentSoft,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: textHigh,
      unselectedLabelColor: textMuted,
      indicatorColor: accent,
      dividerColor: line,
    ),
    listTileTheme: ListTileThemeData(iconColor: textMedium),
    inputDecorationTheme: InputDecorationTheme(
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: textMuted),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accent, width: 2),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accentSoft,
      selectionHandleColor: accent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: container,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accentSoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? text : textMedium,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: text)
            : TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textMedium,
              ),
      ),
    ),
    // Side rail used instead of the bottom bar on tablets; same look.
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: container,
      indicatorColor: accentSoft,
      selectedIconTheme: IconThemeData(color: text),
      unselectedIconTheme: IconThemeData(color: textMedium),
      selectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: text,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textMedium,
      ),
    ),
    extensions: <ThemeExtension<dynamic>>[
      AppColorExtension(
        container: container,
        card: card,
        textHigh: textHigh,
        textMuted: textMuted,
        line: line,
        primarySoft: accentSoft,
        highlight: highlight,
      ),
    ],
  );
}

final lightTheme = _buildTheme(
  brightness: Brightness.light,
  background: AppColors.background,
  container: AppColors.container,
  card: AppColors.card,
  line: AppColors.line,
  text: AppColors.text,
  textMedium: AppColors.textMedium,
  textMuted: AppColors.textMuted,
  textHigh: AppColors.textHigh,
  accent: AppColors.accent,
  onAccent: AppColors.onAccent,
  accentSoft: AppColors.accentSoft,
  highlight: AppColors.highlight,
);

final darkTheme = _buildTheme(
  brightness: Brightness.dark,
  background: AppColors.dbackground,
  container: AppColors.dcontainer,
  card: AppColors.dcard,
  line: AppColors.dline,
  text: AppColors.dtext,
  textMedium: AppColors.dtextMedium,
  textMuted: AppColors.dtextMuted,
  textHigh: AppColors.dtextHigh,
  accent: AppColors.daccent,
  onAccent: AppColors.donAccent,
  accentSoft: AppColors.daccentSoft,
  highlight: AppColors.dhighlight,
);
