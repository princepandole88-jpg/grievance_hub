// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GrievanceConstants {
  static const List<String> categories = [
    'Hostel',
    'Academics & Exams',
    'Lab Facilities',
    'Harassment / Ragging',
    'Infrastructure',
    'Library & Wi-Fi',
    'Other',
  ];

  static const List<String> levels = [
    'Department',
    'Institute',
    'University',
  ];

  static const List<String> statuses = [
    'Submitted',
    'Under Review',
    'Escalated',
    'Resolved',
  ];

  static String nextLevel(String current) {
    final idx = levels.indexOf(current);
    if (idx >= 0 && idx < levels.length - 1) {
      return levels[idx + 1];
    }
    return 'University';
  }

  static bool canEscalate(String level, String status) {
    return level != 'University' && status != 'Resolved';
  }
}

class GrievanceTheme {
  static const Color seed = Color(0xFF1D4ED8);
  static const Color navy = Color(0xFF0F172A);
  static const Color slate = Color(0xFF475569);
  static const Color surfaceBg = Color(0xFFF1F5F9);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceBg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: seed, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Submitted':
        return const Color(0xFF2563EB);
      case 'Under Review':
        return const Color(0xFFD97706);
      case 'Escalated':
        return const Color(0xFFDC2626);
      case 'Resolved':
        return const Color(0xFF059669);
      default:
        return slate;
    }
  }

  static Color statusBg(String status) {
    switch (status) {
      case 'Submitted':
        return const Color(0xFFDBEAFE);
      case 'Under Review':
        return const Color(0xFFFEF3C7);
      case 'Escalated':
        return const Color(0xFFFEE2E2);
      case 'Resolved':
        return const Color(0xFFD1FAE5);
      default:
        return const Color(0xFFE2E8F0);
    }
  }

  static IconData statusIcon(String status) {
    switch (status) {
      case 'Submitted':
        return Icons.inbox_rounded;
      case 'Under Review':
        return Icons.manage_search_rounded;
      case 'Escalated':
        return Icons.trending_up_rounded;
      case 'Resolved':
        return Icons.check_circle_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  static Color levelColor(String level) {
    switch (level) {
      case 'Department':
        return const Color(0xFF0284C7);
      case 'Institute':
        return const Color(0xFF7C3AED);
      case 'University':
        return const Color(0xFFBE123C);
      default:
        return slate;
    }
  }

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Hostel':
        return Icons.hotel_rounded;
      case 'Academics & Exams':
        return Icons.school_rounded;
      case 'Lab Facilities':
        return Icons.science_rounded;
      case 'Harassment / Ragging':
        return Icons.shield_rounded;
      case 'Infrastructure':
        return Icons.apartment_rounded;
      case 'Library & Wi-Fi':
        return Icons.wifi_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  static String formatRelative(DateTime dt) {
    final local = dt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  static String formatFull(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year} • $hh:$mm';
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final fg = GrievanceTheme.statusColor(status);
    final bg = GrievanceTheme.statusBg(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(GrievanceTheme.statusIcon(status), size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level});
  final String level;

  @override
  Widget build(BuildContext context) {
    final color = GrievanceTheme.levelColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.layers_rounded, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            level,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
