import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_semantic_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Assembles the two ThemeData objects the app runs on.
///
/// In main.dart:
/// ```dart
/// theme: AppTheme.light,
/// darkTheme: AppTheme.dark,
/// themeMode: ThemeMode.system,
/// ```
abstract final class AppTheme {
  static ThemeData get light => _build(_lightScheme, NovaColors.light);

  static ThemeData get dark => _build(_darkScheme, NovaColors.dark);

  static const OutlinedBorder _controlShape =
      RoundedRectangleBorder(borderRadius: AppRadius.control);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.black,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.grey100,
    onPrimaryContainer: AppColors.black,
    secondary: AppColors.accent,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.accentContainer,
    onSecondaryContainer: AppColors.accent,
    tertiary: AppColors.sale,
    onTertiary: AppColors.white,
    error: AppColors.sale,
    onError: AppColors.white,
    errorContainer: AppColors.saleContainer,
    onErrorContainer: Color(0xFF7A1220),
    surface: AppColors.white,
    onSurface: AppColors.ink,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.grey50,
    surfaceContainer: AppColors.grey50,
    surfaceContainerHigh: AppColors.grey100,
    surfaceContainerHighest: AppColors.grey200,
    onSurfaceVariant: AppColors.grey500,
    outline: AppColors.grey300,
    outlineVariant: AppColors.grey200,
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.grey900,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.accentOnDark,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.white,
    onPrimary: AppColors.black,
    primaryContainer: AppColors.grey800,
    onPrimaryContainer: AppColors.white,
    secondary: AppColors.accentOnDark,
    onSecondary: AppColors.black,
    secondaryContainer: Color(0xFF0E2E45),
    onSecondaryContainer: AppColors.accentOnDark,
    tertiary: AppColors.saleOnDark,
    onTertiary: AppColors.black,
    error: AppColors.saleOnDark,
    onError: AppColors.black,
    errorContainer: Color(0xFF4A1116),
    onErrorContainer: Color(0xFFFFC9CC),
    surface: AppColors.grey900,
    onSurface: AppColors.white,
    surfaceContainerLowest: AppColors.black,
    surfaceContainerLow: Color(0xFF121212),
    surfaceContainer: Color(0xFF171717),
    surfaceContainerHigh: AppColors.grey800,
    surfaceContainerHighest: Color(0xFF262626),
    onSurfaceVariant: AppColors.grey400,
    outline: AppColors.grey700,
    outlineVariant: Color(0xFF262626),
    shadow: AppColors.black,
    scrim: AppColors.black,
    inverseSurface: AppColors.white,
    onInverseSurface: AppColors.black,
    inversePrimary: AppColors.accent,
  );

  static ThemeData _build(ColorScheme scheme, NovaColors colors) {
    final bool isDark = scheme.brightness == Brightness.dark;
    final TextTheme text = AppTypography.textTheme(
      primary: scheme.onSurface,
      secondary: scheme.onSurfaceVariant,
    );

    return ThemeData(
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      disabledColor: scheme.onSurfaceVariant,
      splashFactory: InkRipple.splashFactory,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      extensions: <ThemeExtension<dynamic>>[colors],

      // Top bar: white, flat, black text, left aligned. The scroll shadow is
      // off on purpose, a shadow line under the bar cheapens the page.
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpacing.lg,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 22),
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),

      // Bottom bar: no pill indicator, no elevation. Selection is weight and
      // colour, the way the adidas app does it.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onSurface : colors.navUnselected,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? scheme.onSurface : colors.navUnselected,
          );
        }),
      ),

      filledButtonTheme: FilledButtonThemeData(style: _filledButton(scheme, text)),
      elevatedButtonTheme: ElevatedButtonThemeData(style: _filledButton(scheme, text)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _outlinedButton(scheme, text)),
      textButtonTheme: TextButtonThemeData(style: _textButton(scheme, text)),
      iconButtonTheme: IconButtonThemeData(style: _iconButton(scheme)),

      // Product card: white, no shadow, 8px corners. The photo carries it.
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),

      // Size and colour chips: square-ish, 1px border, black when selected.
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: colors.chipSelectedBackground,
        disabledColor: scheme.surfaceContainerHigh,
        checkmarkColor: colors.chipSelectedForeground,
        showCheckmark: false,
        side: BorderSide(color: colors.chipBorder),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
        labelStyle: text.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelMedium?.copyWith(color: colors.chipSelectedForeground),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        elevation: 0,
        pressElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Search field and forms: grey fill, no border until focus, then black.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? scheme.surfaceContainerHigh : AppColors.grey50,
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: text.bodySmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: _inputBorder(Colors.transparent),
        enabledBorder: _inputBorder(Colors.transparent),
        disabledBorder: _inputBorder(Colors.transparent),
        focusedBorder: _inputBorder(scheme.onSurface, width: 1.4),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 1.4),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        isDense: false,
      ),

      // Size picker, filters, sort, and anything that slides up from the bottom.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        clipBehavior: Clip.antiAlias,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.grey100 : AppColors.grey900,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: isDark ? AppColors.ink : AppColors.white,
        ),
        actionTextColor: isDark ? AppColors.accent : AppColors.accentOnDark,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        contentTextStyle: text.bodyMedium,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
        indicatorColor: scheme.onSurface,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStatePropertyAll<Color?>(scheme.onSurface.withValues(alpha: 0.04)),
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.onSurface,
        linearTrackColor: scheme.surfaceContainerHigh,
        circularTrackColor: scheme.surfaceContainerHigh,
      ),

      badgeTheme: BadgeThemeData(
        backgroundColor: colors.discountBackground,
        textColor: colors.discountForeground,
        textStyle: AppPriceStyles.badge(colors.discountForeground),
      ),

      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.onSurface,
          borderRadius: AppRadius.smAll,
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.surface),
        waitDuration: const Duration(milliseconds: 400),
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.onSurface,
        selectionColor: scheme.secondary.withValues(alpha: 0.25),
        selectionHandleColor: scheme.onSurface,
      ),
    );
  }

  static ButtonStyle _filledButton(ColorScheme scheme, TextTheme text) {
    final Color background = scheme.primary;
    final Color foreground = scheme.onPrimary;
    final Color pressed = scheme.brightness == Brightness.light
        ? AppColors.grey800
        : AppColors.grey200;

    return ButtonStyle(
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurface.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.pressed)) return pressed;
        return background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurface.withValues(alpha: 0.38);
        }
        return foreground;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed)) return foreground.withValues(alpha: 0.10);
        if (states.contains(WidgetState.hovered)) return foreground.withValues(alpha: 0.06);
        return null;
      }),
      elevation: const WidgetStatePropertyAll<double>(0),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(52)),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(_controlShape),
      tapTargetSize: MaterialTapTargetSize.padded,
      animationDuration: const Duration(milliseconds: 150),
    );
  }

  static ButtonStyle _outlinedButton(ColorScheme scheme, TextTheme text) {
    return ButtonStyle(
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      foregroundColor: WidgetStatePropertyAll<Color?>(scheme.onSurface),
      backgroundColor: const WidgetStatePropertyAll<Color?>(Colors.transparent),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed)) {
          return scheme.onSurface.withValues(alpha: 0.08);
        }
        return null;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: scheme.outlineVariant);
        }
        return BorderSide(color: scheme.onSurface, width: 1.2);
      }),
      elevation: const WidgetStatePropertyAll<double>(0),
      minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(52)),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(_controlShape),
      animationDuration: const Duration(milliseconds: 150),
    );
  }

  static ButtonStyle _textButton(ColorScheme scheme, TextTheme text) {
    return ButtonStyle(
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      foregroundColor: WidgetStatePropertyAll<Color?>(scheme.onSurface),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed)) {
          return scheme.onSurface.withValues(alpha: 0.08);
        }
        return null;
      }),
      minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 44)),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(_controlShape),
    );
  }

  static ButtonStyle _iconButton(ColorScheme scheme) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurface.withValues(alpha: 0.38);
        }
        return scheme.onSurface;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed)) {
          return scheme.onSurface.withValues(alpha: 0.08);
        }
        return null;
      }),
      iconSize: const WidgetStatePropertyAll<double>(22),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(_controlShape),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.control,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
