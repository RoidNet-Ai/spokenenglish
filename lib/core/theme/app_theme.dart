import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

class AppTheme {
  AppTheme._();

  /// A font family a capture harness can add, because a test renderer's default
  /// font carries no Arabic glyphs and would draw boxes. Null in the app: a
  /// phone supplies its own Arabic face.
  static List<String>? captureFontFallback;

  static ThemeData build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(AppConfig.seedColorValue),
      brightness: brightness,
    );
    // Arabic carries marks above and below the line, so every text style gets
    // room: a tight line height clips a hamza on the first line of a screen.
    final fallback = captureFontFallback;
    // In a capture run the renderer's default family draws boxes, so the family
    // the harness loads is named explicitly; on a device this stays null and the
    // platform font is used.
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fallback == null ? null : 'Roboto',
    );
    final text = base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(height: 1.45),
      titleLarge: base.textTheme.titleLarge?.copyWith(height: 1.45),
      titleMedium: base.textTheme.titleMedium?.copyWith(height: 1.45),
      titleSmall: base.textTheme.titleSmall?.copyWith(height: 1.45),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.55),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.55),
      bodySmall: base.textTheme.bodySmall?.copyWith(height: 1.5),
      labelLarge: base.textTheme.labelLarge?.copyWith(height: 1.4),
      labelMedium: base.textTheme.labelMedium?.copyWith(height: 1.4),
      labelSmall: base.textTheme.labelSmall?.copyWith(height: 1.4),
    );
    TextStyle? withFallback(TextStyle? style) => fallback == null
        ? style
        : style?.copyWith(fontFamily: 'Roboto', fontFamilyFallback: fallback);
    return base.copyWith(
      textTheme: fallback == null ? text : text.apply(fontFamilyFallback: fallback),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: withFallback(
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(withFallback(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      listTileTheme: const ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
    );
  }
}
