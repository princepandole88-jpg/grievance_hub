// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GrievanceSlaInfo {
  const GrievanceSlaInfo({
    required this.label,
    required this.isOverdue,
    required this.hoursRemaining,
    required this.targetHours,
  });

  final String label;
  final bool isOverdue;
  final int hoursRemaining;
  final int targetHours;
}

class SimilarGrievanceMatch {
  const SimilarGrievanceMatch({
    required this.id,
    required this.title,
    required this.level,
    required this.status,
    required this.matchPercent,
  });

  final int id;
  final String title;
  final String level;
  final String status;
  final int matchPercent;
}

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

  /// Computes urgency level from category (no schema migration required).
  static String priorityOf(String category) {
    if (category == 'Harassment / Ragging') return 'CRITICAL';
    if (category == 'Hostel' || category == 'Academics & Exams') return 'HIGH';
    return 'NORMAL';
  }

  /// Target SLA resolution window per academic tier.
  static int slaHoursForLevel(String level) {
    switch (level) {
      case 'Department':
        return 24;
      case 'Institute':
        return 48;
      case 'University':
        return 72;
      default:
        return 48;
    }
  }

  /// Evaluates SLA countdown or breach for a ticket.
  static GrievanceSlaInfo slaInfo({
    required String level,
    required String status,
    required DateTime createdAt,
    DateTime? now,
  }) {
    final target = slaHoursForLevel(level);
    if (status == 'Resolved') {
      return GrievanceSlaInfo(
        label: 'SLA Met',
        isOverdue: false,
        hoursRemaining: target,
        targetHours: target,
      );
    }
    final current = (now ?? DateTime.now().toUtc());
    final elapsedHours = current.difference(createdAt.toUtc()).inHours;
    final remaining = target - elapsedHours;
    if (remaining <= 0) {
      final overdueBy = remaining.abs();
      return GrievanceSlaInfo(
        label: overdueBy == 0 ? 'SLA Due Now' : 'Overdue ${overdueBy}h',
        isOverdue: true,
        hoursRemaining: remaining,
        targetHours: target,
      );
    }
    return GrievanceSlaInfo(
      label: '${remaining}h SLA left',
      isOverdue: false,
      hoursRemaining: remaining,
      targetHours: target,
    );
  }

  static const Set<String> _stopWords = {
    'the',
    'and',
    'for',
    'with',
    'that',
    'this',
    'from',
    'have',
    'has',
    'not',
    'are',
    'was',
    'were',
    'our',
    'your',
    'been',
    'into',
    'near',
    'out',
    'all',
    'too',
    'very',
    'can',
    'will',
  };

  static Set<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && !_stopWords.contains(w))
        .toSet();
  }

  /// Duplicate Issue Radar: detects similar unresolved tickets so students can
  /// endorse an existing issue instead of creating duplicate noise.
  static List<SimilarGrievanceMatch> findSimilar({
    required String queryTitle,
    required String category,
    required Iterable<({int id, String title, String category, String level, String status})>
        candidates,
    int minPercent = 30,
  }) {
    final qTokens = _tokenize(queryTitle);
    if (qTokens.length < 2) return const [];

    final matches = <SimilarGrievanceMatch>[];
    for (final c in candidates) {
      if (c.status == 'Resolved') continue;
      final cTokens = _tokenize(c.title);
      if (cTokens.isEmpty) continue;
      final overlap = qTokens.intersection(cTokens).length;
      if (overlap == 0) continue;

      final union = qTokens.union(cTokens).length;
      var score = ((overlap / union) * 100).round();
      if (c.category == category) {
        score = (score + 18).clamp(0, 99);
      }
      if (score >= minPercent) {
        matches.add(
          SimilarGrievanceMatch(
            id: c.id,
            title: c.title,
            level: c.level,
            status: c.status,
            matchPercent: score,
          ),
        );
      }
    }

    matches.sort((a, b) => b.matchPercent.compareTo(a.matchPercent));
    return matches.take(2).toList();
  }
}

/// Judicial & constitutional color palette:
/// Deep burgundy/mahogany, antique legal gold, warm parchment, and charcoal ink.
class GrievanceTheme {
  static const Color seed = Color(0xFF6B1D2A); // Deep Judicial Burgundy
  static const Color burgundyDeep = Color(0xFF47121B);
  static const Color gold = Color(0xFFB48A2C); // Antique Brass / Legal Gold
  static const Color goldLight = Color(0xFFD8B75A);
  static const Color navy = Color(0xFF1F1A17); // Rich Charcoal Ink
  static const Color slate = Color(0xFF5F564D); // Warm Stone Gray
  static const Color surfaceBg = Color(0xFFF6F1E7); // Warm Parchment Ivory
  static const Color cardLight = Color(0xFFFFFCF7); // Soft Cream Card
  static const Color borderLight = Color(0xFFE0D5C2); // Parchment Border
  static const Color darkBg = Color(0xFF141110); // Obsidian Mahogany
  static const Color darkCard = Color(0xFF1E1917); // Espresso Chamber
  static const Color darkBorder = Color(0xFF3A302B); // Bronze Border

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      primary: seed,
      secondary: gold,
      brightness: Brightness.light,
      surface: cardLight,
      onSurface: navy,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceBg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: navy,
        displayColor: navy,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardLight,
        foregroundColor: navy,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLight),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: seed.withValues(alpha: 0.14),
        side: const BorderSide(color: borderLight),
        labelStyle: const TextStyle(color: navy, fontSize: 12.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFAF6EE),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCFC2AC)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: seed, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      primary: goldLight,
      secondary: const Color(0xFF9F3A4B),
      brightness: Brightness.dark,
      surface: darkCard,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBg,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkCard,
        foregroundColor: Color(0xFFF5EFE4),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF171311),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: goldLight, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Submitted':
        return const Color(0xFF6B1D2A);
      case 'Under Review':
        return const Color(0xFF9A6B16);
      case 'Escalated':
        return const Color(0xFFB91C1C);
      case 'Resolved':
        return const Color(0xFF1F6B4B);
      case 'Endorsed':
        return const Color(0xFF8C6220);
      case 'Feedback':
        return const Color(0xFFB48A2C);
      default:
        return slate;
    }
  }

  static Color statusBg(String status) {
    switch (status) {
      case 'Submitted':
        return const Color(0xFFF3E2E5);
      case 'Under Review':
        return const Color(0xFFF8EED2);
      case 'Escalated':
        return const Color(0xFFFEE2E2);
      case 'Resolved':
        return const Color(0xFFDCF0E6);
      default:
        return const Color(0xFFE7DFD0);
    }
  }

  static IconData statusIcon(String status) {
    switch (status) {
      case 'Submitted':
        return Icons.inbox_rounded;
      case 'Under Review':
        return Icons.gavel_rounded;
      case 'Escalated':
        return Icons.trending_up_rounded;
      case 'Resolved':
        return Icons.verified_rounded;
      case 'Endorsed':
        return Icons.groups_rounded;
      case 'Feedback':
        return Icons.star_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  static Color levelColor(String level) {
    switch (level) {
      case 'Department':
        return const Color(0xFF8C6220); // Bronze / Brass
      case 'Institute':
        return const Color(0xFF6B1D2A); // Judicial Burgundy
      case 'University':
        return const Color(0xFF2B2420); // Supreme Charcoal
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = (level == 'University' && isDark)
        ? GrievanceTheme.goldLight
        : GrievanceTheme.levelColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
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

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.category});
  final String category;

  @override
  Widget build(BuildContext context) {
    final priority = GrievanceConstants.priorityOf(category);
    if (priority == 'NORMAL') return const SizedBox.shrink();

    final isCritical = priority == 'CRITICAL';
    final fg = isCritical ? const Color(0xFF991B1B) : const Color(0xFF8C5308);
    final bg = isCritical ? const Color(0xFFFEE2E2) : const Color(0xFFFEF0D1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCritical ? Icons.shield_rounded : Icons.priority_high_rounded,
            size: 12,
            color: fg,
          ),
          const SizedBox(width: 3),
          Text(
            priority,
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class SlaBadge extends StatelessWidget {
  const SlaBadge({
    super.key,
    required this.level,
    required this.status,
    required this.createdAt,
  });

  final String level;
  final String status;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    final info = GrievanceConstants.slaInfo(
      level: level,
      status: status,
      createdAt: createdAt,
    );
    final Color color;
    if (status == 'Resolved') {
      color = const Color(0xFF1F6B4B);
    } else if (info.isOverdue) {
      color = const Color(0xFFB91C1C);
    } else if (info.hoursRemaining <= 8) {
      color = const Color(0xFF9A6B16);
    } else {
      color = const Color(0xFF8C6220);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            info.isOverdue ? Icons.warning_amber_rounded : Icons.timer_outlined,
            size: 12.5,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            info.label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
