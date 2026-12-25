// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grievance_hub/screens/login_screen.dart';
import 'package:grievance_hub/ui/grievance_theme.dart';

void main() {
  group('GrievanceConstants', () {
    test('escalates through Department -> Institute -> University', () {
      expect(GrievanceConstants.nextLevel('Department'), 'Institute');
      expect(GrievanceConstants.nextLevel('Institute'), 'University');
      expect(GrievanceConstants.nextLevel('University'), 'University');
    });

    test('canEscalate returns false for University or Resolved tickets', () {
      expect(GrievanceConstants.canEscalate('Department', 'Submitted'), isTrue);
      expect(
        GrievanceConstants.canEscalate('Institute', 'Under Review'),
        isTrue,
      );
      expect(GrievanceConstants.canEscalate('University', 'Escalated'), isFalse);
      expect(GrievanceConstants.canEscalate('Department', 'Resolved'), isFalse);
    });

    test('derives CRITICAL / HIGH / NORMAL priority from category', () {
      expect(
        GrievanceConstants.priorityOf('Harassment / Ragging'),
        'CRITICAL',
      );
      expect(GrievanceConstants.priorityOf('Hostel'), 'HIGH');
      expect(GrievanceConstants.priorityOf('Academics & Exams'), 'HIGH');
      expect(GrievanceConstants.priorityOf('Lab Facilities'), 'NORMAL');
    });

    test('computes SLA countdown and overdue state accurately', () {
      final base = DateTime.utc(2026, 12, 26, 12);
      final overdue = GrievanceConstants.slaInfo(
        level: 'Department',
        status: 'Submitted',
        createdAt: base.subtract(const Duration(hours: 30)),
        now: base,
      );
      expect(overdue.isOverdue, isTrue);
      expect(overdue.label, 'Overdue 6h');

      final active = GrievanceConstants.slaInfo(
        level: 'Institute',
        status: 'Under Review',
        createdAt: base.subtract(const Duration(hours: 10)),
        now: base,
      );
      expect(active.isOverdue, isFalse);
      expect(active.label, '38h SLA left');

      final resolved = GrievanceConstants.slaInfo(
        level: 'Department',
        status: 'Resolved',
        createdAt: base.subtract(const Duration(days: 5)),
        now: base,
      );
      expect(resolved.isOverdue, isFalse);
      expect(resolved.label, 'SLA Met');
    });

    test('Duplicate Issue Radar finds similar active tickets and ignores resolved',
        () {
      final matches = GrievanceConstants.findSimilar(
        queryTitle: 'geyser not working hostel block B',
        category: 'Hostel',
        candidates: const [
          (
            id: 101,
            title: 'Hot water geysers not working in Hostel Block B',
            category: 'Hostel',
            level: 'Institute',
            status: 'Escalated',
          ),
          (
            id: 104,
            title: 'Library Wi-Fi dead zone near Reading Hall C',
            category: 'Library & Wi-Fi',
            level: 'Institute',
            status: 'Resolved',
          ),
        ],
      );
      expect(matches, isNotEmpty);
      expect(matches.first.id, 101);
      expect(matches.first.matchPercent, greaterThanOrEqualTo(50));
    });
  });

  group('StatusBadge & LevelBadge', () {
    testWidgets('renders status, level, and priority badges', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StatusBadge(status: 'Escalated'),
                LevelBadge(level: 'Institute'),
                PriorityBadge(category: 'Harassment / Ragging'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Escalated'), findsOneWidget);
      expect(find.text('Institute'), findsOneWidget);
      expect(find.text('CRITICAL'), findsOneWidget);
    });
  });

  group('Two-Step Login Flow', () {
    testWidgets(
      'role selection navigates to dedicated login page and authenticates',
      (tester) async {
        PortalSession? captured;
        await tester.pumpWidget(
          MaterialApp(
            home: RoleSelectionScreen(
              isDarkMode: false,
              onToggleTheme: () {},
              onAuthenticated: (s) => captured = s,
            ),
          ),
        );

        // Page 1 shows only the two portal cards (no password field yet).
        expect(find.text('Student Portal'), findsOneWidget);
        expect(find.text('Committee / Authority'), findsOneWidget);
        expect(find.text('Password *'), findsNothing);

        // Navigate to Page 2 for Committee / Authority login.
        await tester.tap(find.text('Committee / Authority'));
        await tester.pumpAndSettle();
        expect(find.text('Committee / Authority Login'), findsOneWidget);
        expect(find.text('Password *'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).first,
          'Dr. S. Kulkarni',
        );
        await tester.enterText(
          find.byType(TextFormField).last,
          'demo1234',
        );

        final signInBtn = find.text('Sign In to Committee Console');
        await tester.ensureVisible(signInBtn);
        await tester.tap(signInBtn);
        await tester.pumpAndSettle();

        expect(captured?.isCommittee, isTrue);
        expect(captured?.displayName, 'Dr. S. Kulkarni');
        expect(captured?.committeeTier, 'Department');
      },
    );
  });
}
