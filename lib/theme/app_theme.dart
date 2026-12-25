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
    this.correct,
    this.wrong,
    this.correctSoft,
    this.wrongSoft,
    this.edge,
    this.primaryEdge,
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

  /// Quiz: the right answer's border and check mark.
  final Color? correct;

  /// Quiz: a wrong pick's border and cross.
  final Color? wrong;

  /// Quiz: behind the result of a right and a wrong answer.
  final Color? correctSoft;
  final Color? wrongSoft;

  /// The lower edge of a raised card and of a raised main button.
  final Color? edge;
  final Color? primaryEdge;

  @override
  AppColorExtension copyWith({
    Color? container,
    Color? card,
    Color? textHigh,
    Color? textMuted,
    Color? line,
    Color? primarySoft,
    Color? highlight,
    Color? correct,
    Color? wrong,
    Color? correctSoft,
    Color? wrongSoft,
    Color? edge,
    Color? primaryEdge,
  }) {
    return AppColorExtension(
      container: container ?? this.container,
      card: card ?? this.card,
      textHigh: textHigh ?? this.textHigh,
      textMuted: textMuted ?? this.textMuted,
      line: line ?? this.line,
      primarySoft: primarySoft ?? this.primarySoft,
      highlight: highlight ?? this.highlight,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      correctSoft: correctSoft ?? this.correctSoft,
      wrongSoft: wrongSoft ?? this.wrongSoft,
      edge: edge ?? this.edge,
      primaryEdge: primaryEdge ?? this.primaryEdge,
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
      correct: Color.lerp(correct, other.correct, t),
      wrong: Color.lerp(wrong, other.wrong, t),
      correctSoft: Color.lerp(correctSoft, other.correctSoft, t),
      wrongSoft: Color.lerp(wrongSoft, other.wrongSoft, t),
      edge: Color.lerp(edge, other.edge, t),
      primaryEdge: Color.lerp(primaryEdge, other.primaryEdge, t),
    );
  }
}

/// The app's original green palette (1.8 and earlier), applied to the v2
/// layout. Every text colour reaches at least 4.5:1 on the surfaces it sits
/// on; values tuned for that are noted. See docs/color-guide.md.
class AppColors {
  // Light theme
  static const Color background = Color(0xFFD8EFD3);
  static const Color container = Color(0xFFCAE8BD);
  static const Color card = Color(0xFFB3D8A8);
  static const Color line = Color(0xFF9DC892);
  static const Color text = Color(0xFF0D3619);
  // Muted and medium text: the original #476450 deepened so it reads on the
  // card green (#476450 was 4.2:1 there).
  static const Color textMedium = Color(0xFF3A5442);
  static const Color textMuted = Color(0xFF3F5C48);
  static const Color textHigh = Color(0xFF196519);
  // Icons, links, switches and sliders use the deep heading green: the
  // original accent #80AF81 was about 2:1 on the background.
  static const Color accent = Color(0xFF196519);
  static const Color onAccent = Color(0xFFD8EFD3);
  // The original accent: selected tab, chip and segment fill, and the song
  // page's buttons (with [text] on it, 5.4:1, as in the original app).
  static const Color accentSoft = Color(0xFF80AF81);
  // The original yellow at 30% over the background, made opaque.
  static const Color highlight = Color(0xFFE4EEA5);

  // Dark theme. Cards use the original container green: on the original
  // card green #357943 no muted or green text could reach 4.5:1. Tonal
  // fills (navigation bar, tiles, pill tracks) sit between the background
  // and the cards, so they still show inside a card.
  static const Color dbackground = Color(0xFF1F4529);
  static const Color dcontainer = Color(0xFF214D2D);
  static const Color dcard = Color(0xFF255F38);
  static const Color dline = Color(0xFF357943);
  static const Color dtext = Color(0xFFECECEC);
  // Lifted from the original grey #A9A9A9 (3.2:1 on the cards).
  static const Color dtextMedium = Color(0xFFD4D4D4);
  static const Color dtextMuted = Color(0xFFC8C8C8);
  // Lifted from the original #63B467 (3:1 on the cards).
  static const Color dtextHigh = Color(0xFFA3DDA3);
  static const Color daccent = Color(0xFFA3DDA3);
  static const Color donAccent = Color(0xFF1F4529);
  // The original dark button green: selected fills and the song page's
  // buttons (with [dtext] on it, 4.9:1).
  static const Color daccentSoft = Color(0xFF2F7340);
  // The original yellow at 22% over the background, made opaque.
  static const Color dhighlight = Color(0xFF506A2D);

  /// Delete actions and error text (same red as the themes' error colour).
  static const Color destructive = Color(0xFFF44336);

  /// Fill of a delete button in a confirmation dialog, light and dark:
  /// deep enough that its white label stays readable (about 5.6:1).
  static const Color destructiveFill = Color(0xFFC62828);

  /// Quiz marks: the right answer and a wrong pick, light and dark. Always
  /// shown with an icon too, never by colour alone.
  static const Color correct = Color(0xFF196519);
  static const Color wrong = Color(0xFFB71C1C);
  static const Color dcorrect = Color(0xFFA3DDA3);
  static const Color dwrong = Color(0xFFFFB4AB);

  /// Quiz result panels.
  static const Color correctSoft = Color(0xFFC9F0A4);
  static const Color wrongSoft = Color(0xFFFFDAD6);
  static const Color dcorrectSoft = Color(0xFF27613A);
  static const Color dwrongSoft = Color(0xFF4F2323);

  /// Lower edges of raised cards and main buttons.
  static const Color edge = Color(0xFF80AF81);
  static const Color primaryEdge = Color(0xFF0D3F0D);
  static const Color dedge = Color(0xFF3F8A50);
  static const Color dprimaryEdge = Color(0xFF6BAA6E);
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
  required Color correct,
  required Color wrong,
  required Color correctSoft,
  required Color wrongSoft,
  required Color edge,
  required Color primaryEdge,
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
    // Sheets, dialogs and menus use the page colour, one layer apart from
    // the card-green groups inside them and the card-green lists behind
    // them, so each level reads at a glance.
    dialogTheme: DialogThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: text,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: background,
      dragHandleColor: textMuted,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: background,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shadowColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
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
      filled: true,
      fillColor: card,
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
        correct: correct,
        wrong: wrong,
        correctSoft: correctSoft,
        wrongSoft: wrongSoft,
        edge: edge,
        primaryEdge: primaryEdge,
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
  correct: AppColors.correct,
  wrong: AppColors.wrong,
  correctSoft: AppColors.correctSoft,
  wrongSoft: AppColors.wrongSoft,
  edge: AppColors.edge,
  primaryEdge: AppColors.primaryEdge,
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
  correct: AppColors.dcorrect,
  wrong: AppColors.dwrong,
  correctSoft: AppColors.dcorrectSoft,
  wrongSoft: AppColors.dwrongSoft,
  edge: AppColors.dedge,
  primaryEdge: AppColors.dprimaryEdge,
);
