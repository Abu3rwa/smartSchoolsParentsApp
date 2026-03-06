import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Single source of truth for parent app visual tokens and theme.
/// Keep semantic names stable so feature screens remain maintainable.
abstract final class AppColors {
  // Brand
  // Previous palette:
  // static const Color brandBlueDark = Color(0xFF0F3D7A); // #0F3D7A
  // static const Color brandBlue = Color(0xFF1E5FBF);     // #1E5FBF
  // static const Color brandBlueLight = Color(0xFF4A8DE6); // #4A8DE6
  // Muted blue palette:
  // static const Color brandBlueDark = Color(0xFF1E2F4D); // #1E2F4D
  // static const Color brandBlue = Color(0xFF2F4B75); // #2F4B75
  // static const Color brandBlueLight = Color(0xFF5E7BA6); // #5E7BA6
  static const Color brandBlueDark = Color(0xFF3E2D66); // #3E2D66
  static const Color brandBlue = Color(0xFF5F4B8B); // #5F4B8B
  static const Color brandBlueLight = Color(0xFF8A74BD); // #8A74BD

  // Surfaces and shell backgrounds
  // static const Color scaffoldBackground = Color(0xFFF4F6FA); // #F4F6FA
  // static const Color cardBackground = Color(0xFFFFFFFF); // #FFFFFF
  // static const Color sectionTint = Color(0xFFEEF2F7); // #EEF2F7
  static const Color scaffoldBackground = Color(0xFFF6F3FA); // #F6F3FA
  static const Color cardBackground = Color(0xFFFFFFFF); // #FFFFFF
  static const Color sectionTint = Color(0xFFF1ECF8); // #F1ECF8
  static const Color authPanelBackground = Color(0xFFF0F4FB);
  static const Color shellGradientTop = Color(0xFFF7FAFF);
  static const Color shellGradientBottom = Color(0xFFF2F6FD);
  static const Color splashGradientStart = Color(0xFFEAF2FF);
  static const Color splashGradientEnd = Color(0xFFF7FAFF);

  // Attendance
  static const Color attendanceGood = Color(0xFF198754);
  static const Color attendanceWarning = Color(0xFFB7791F);
  static const Color attendanceLow = Color(0xFFC53030);

  // Request status
  static const Color statusPending = Color(0xFFB7791F);
  static const Color statusApproved = attendanceGood;
  static const Color statusRejected = attendanceLow;
  static const Color statusCancelled = Color(0xFF6B7280);

  // Update/message type accents
  static const Color typeGrade = Color(0xFFD97706);
  static const Color typeAttendance = Color(0xFF0F766E);
  static const Color typeAnnouncement = Color(0xFF2563EB);
  static const Color typeReport = Color(0xFF1D4ED8);
  static const Color typeHomework = Color(0xFF0F766E);
  static const Color typeRequest = Color(0xFFC2410C);
  static const Color typeDefault = Color(0xFF64748B);

  // Semantic surfaces
  static const Color warningSurface = Color(0xFFFFF7ED);
  static const Color warningBorder = Color(0xFFFED7AA);
  static const Color warningSoft = Color(0xFFFDE68A);
  static const Color warningText = Color(0xFF92400E);

  static const Color criticalSurface = Color(0xFFFEF2F2);
  static const Color criticalBorder = Color(0xFFFECACA);
  static const Color criticalSoft = Color(0xFFFEE2E2);
  static const Color criticalText = Color(0xFF991B1B);

  // Updates page section gradients
  static const Color updatesTodayStart = Color(0xFFE6F0FF);
  static const Color updatesTodayEnd = Color(0xFFDFF6FF);
  static const Color updatesYesterdayStart = Color(0xFFE7FBFF);
  static const Color updatesYesterdayEnd = Color(0xFFF2FDF8);
  static const Color updatesEarlierStart = Color(0xFFF6F8FB);
  static const Color updatesEarlierEnd = Color(0xFFF2F4F8);

  // Navigation / quick actions
  static const Color quickActionAttendance = Color(0xFF0F8A5F);
  static const Color quickActionTimetable = typeReport;
  static const Color quickActionReports = attendanceWarning;
  static const Color quickActionRequests = brandBlue;
  static const Color quickActionUpdates = typeAnnouncement;
  static const Color quickActionAcademics = typeAttendance;
  static const Color quickActionMessages = typeRequest;

  static Color forUpdateType(String type) {
    switch (type) {
      case 'grade_update':
        return typeGrade;
      case 'attendance':
        return typeAttendance;
      case 'announcement':
        return typeAnnouncement;
      case 'daily_report':
      case 'monthly_report':
      case 'ai_report':
      case 'daily_classwork_update':
        return typeReport;
      case 'homework_posted':
      case 'homework_due_reminder':
      case 'homework_graded':
      case 'assignment_posted':
      case 'assignment_graded':
        return typeHomework;
      case 'attendance_request':
      case 'attendance_request_status':
        return typeRequest;
      default:
        return typeDefault;
    }
  }

  static Color forAttendanceRate(double rate) {
    if (rate >= 90) return attendanceGood;
    if (rate >= 80) return attendanceWarning;
    return attendanceLow;
  }

  static Color forScoreRate(double score) => forAttendanceRate(score);

  static Color forRequestStatus(String status) {
    switch (status) {
      case 'approved':
        return statusApproved;
      case 'rejected':
        return statusRejected;
      case 'cancelled':
        return statusCancelled;
      default:
        return statusPending;
    }
  }

  static Color forReportType(String type) {
    switch (type) {
      case 'daily':
        return typeAttendance;
      case 'monthly':
        return typeReport;
      case 'ai':
        return typeAnnouncement;
      default:
        return typeDefault;
    }
  }
}

/// Shared spacing scale for consistent rhythm across parent screens.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets page = EdgeInsets.symmetric(
    horizontal: md,
    vertical: md,
  );
}

/// Common layout constants for responsive pages.
abstract final class AppLayout {
  static const double maxContentWidth = 920;
  static const double maxStateCardWidth = 460;
  static const double maxAuthPanelWidth = 440;
  static const double maxMessageBubbleWidth = 360;
}

ThemeData buildParentTheme() {
  const seed = AppColors.brandBlue;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: Brightness.light,
    surface: const Color(0xFFF7F9FC),
    surfaceContainerHighest: const Color(0xFFE8EEF7),
  );

  const scaffoldBackground = AppColors.scaffoldBackground;
  const cardBackground = AppColors.cardBackground;
  const sectionTint = AppColors.sectionTint;
  const strongShadow = Color(0x1A102B5A);

  final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.light().textTheme);
  final textTheme = baseTextTheme.copyWith(
    displayLarge: baseTextTheme.displayLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.7,
    ),
    headlineMedium: baseTextTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
    ),
    headlineSmall: baseTextTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.35,
    ),
    titleLarge: baseTextTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleMedium: baseTextTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
    ),
    titleSmall: baseTextTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: baseTextTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
    bodyLarge: baseTextTheme.bodyLarge?.copyWith(height: 1.45),
    bodyMedium: baseTextTheme.bodyMedium?.copyWith(height: 1.45),
    bodySmall: baseTextTheme.bodySmall?.copyWith(height: 1.4),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: scaffoldBackground,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    splashFactory: InkRipple.splashFactory,
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant.withValues(alpha: 0.45),
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBackground,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardBackground,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      margin: EdgeInsets.zero,
      shadowColor: strongShadow,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.85),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: TextStyle(
        color: colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: AppColors.brandBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: Colors.white,
        foregroundColor: colorScheme.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: strongShadow,
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: const Color(0xFF111827),
      contentTextStyle: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: const Color(0xFF93C5FD),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 8,
      backgroundColor: AppColors.brandBlueDark,
      indicatorColor: Colors.white.withValues(alpha: 0.15),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Colors.white, size: 26);
        }
        return IconThemeData(
          color: Colors.white.withValues(alpha: 0.65),
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => GoogleFonts.inter(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? Colors.white
              : Colors.white.withValues(alpha: 0.65),
        ),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: AppColors.attendanceLow,
      textColor: Colors.white,
      smallSize: 10,
      largeSize: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      textStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      side: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
      ),
      backgroundColor: sectionTint,
      selectedColor: colorScheme.primary.withValues(alpha: 0.14),
      labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: cardBackground,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cardBackground,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: Colors.transparent,
      iconColor: colorScheme.onSurfaceVariant,
      textColor: colorScheme.onSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.brandBlue,
      foregroundColor: Colors.white,
      elevation: 2,
      hoverElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
