import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const navy = Color(0xFF142B4A);
  static const secondaryNavy = Color(0xFF203D62);
  static const appBackground = Color(0xFFF4F6F9);
  static const surface = Color(0xFFFFFFFF);
  static const primaryText = Color(0xFF1D2939);
  static const secondaryText = Color(0xFF667085);
  static const border = Color(0xFFE5EAF0);
  static const inputFill = Color(0xFFF8F9FB);

  static const success = Color(0xFF067647);
  static const successBackground = Color(0xFFF0FDF4);
  static const successBorder = Color(0xFF86EFAC);
  static const successText = Color(0xFF14532D);
  static const warning = Color(0xFFB54708);
  static const error = Color(0xFFB42318);
  static const information = Color(0xFF175CD3);
  static const informationBackground = Color(0xFFEFF8FF);
  static const errorBackground = Color(0xFFFEF3F2);
  static const errorBorder = Color(0xFFFDA29B);
  static const errorText = Color(0xFF912018);

  static const statusPending = Color(0xFF475467);
  static const statusPendingBackground = Color(0xFFF2F4F7);
  static const statusInProgress = Color(0xFF175CD3);
  static const statusInProgressBackground = Color(0xFFEFF8FF);
  static const statusOnHold = Color(0xFFB54708);
  static const statusOnHoldBackground = Color(0xFFFFFAEB);
  static const statusCompleted = Color(0xFF067647);
  static const statusCompletedBackground = Color(0xFFECFDF3);
  static const statusCancelled = Color(0xFF475467);
  static const statusCancelledBackground = Color(0xFFF2F4F7);

  static const priorityLow = Color(0xFF475467);
  static const priorityLowBackground = Color(0xFFF2F4F7);
  static const priorityMedium = Color(0xFF175CD3);
  static const priorityMediumBackground = Color(0xFFEFF8FF);
  static const priorityHigh = Color(0xFFB54708);
  static const priorityHighBackground = Color(0xFFFFFAEB);
  static const priorityUrgent = Color(0xFFB42318);
  static const priorityUrgentBackground = Color(0xFFFEF3F2);

  // Keep the original names available while existing screens adopt the tokens.
  static const navyLight = secondaryNavy;
  static const canvas = appBackground;
  static const mutedText = secondaryText;

  static const textTheme = TextTheme(
    headlineSmall: TextStyle(
      color: primaryText,
      fontSize: 24,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
    ),
    headlineMedium: TextStyle(
      color: primaryText,
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: TextStyle(
      color: primaryText,
      fontSize: 20,
      height: 1.3,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      color: primaryText,
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(color: primaryText, fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(color: primaryText, fontSize: 14, height: 1.45),
    bodySmall: TextStyle(color: secondaryText, fontSize: 12, height: 1.4),
    labelLarge: TextStyle(
      color: primaryText,
      fontSize: 14,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      color: secondaryText,
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      color: secondaryText,
      fontSize: 11,
      height: 1.3,
      fontWeight: FontWeight.w500,
    ),
    displaySmall: TextStyle(
      color: primaryText,
      fontSize: 30,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
    ),
  );

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: navy,
          onPrimary: surface,
          secondary: secondaryNavy,
          onSecondary: surface,
          surface: surface,
          onSurface: primaryText,
          error: error,
          onError: surface,
          outline: border,
          surfaceContainerHighest: inputFill,
        ),
    scaffoldBackgroundColor: appBackground,
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: surface,
      centerTitle: false,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: surface,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      labelStyle: textTheme.labelLarge,
      hintStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
      errorStyle: textTheme.bodySmall?.copyWith(color: error),
      prefixIconColor: secondaryText,
      suffixIconColor: secondaryText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: navy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: error, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        backgroundColor: navy,
        foregroundColor: surface,
        textStyle: const TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        backgroundColor: secondaryNavy,
        foregroundColor: surface,
        elevation: 0,
        textStyle: const TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        foregroundColor: navy,
        side: const BorderSide(color: border),
        textStyle: const TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        foregroundColor: navy,
        textStyle: const TextStyle(
          fontSize: 14,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.dialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.dialog),
      ),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      modalBackgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: AppElevation.bottomSheet,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.bottomSheet),
        ),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surface,
      elevation: 0,
      height: 72,
      indicatorColor: Color(0xFFEAF0F7),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: primaryText,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: surface),
      actionTextColor: Color(0xFFB2CCFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 1,
      space: AppSpacing.xl,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      side: const BorderSide(color: secondaryText),
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected) ? navy : null,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return states.contains(WidgetState.selected) ? surface : null;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
        return states.contains(WidgetState.selected) ? navy : null;
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: navy,
      linearTrackColor: border,
      circularTrackColor: border,
      refreshBackgroundColor: surface,
      strokeWidth: 3,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  AppRadius._();

  static const double small = 8;
  static const double control = 12;
  static const double input = 12;
  static const double card = 16;
  static const double dialog = 20;
  static const double bottomSheet = 24;
  static const double large = 24;
}

class AppElevation {
  AppElevation._();

  static const double card = 0;
  static const double dialog = 8;
  static const double bottomSheet = 2;
}
