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

  group('LoginScreen', () {
    testWidgets('shows Student and Committee options and enters chosen portal',
        (tester) async {
      PortalSession? captured;
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            isDarkMode: false,
            onToggleTheme: () {},
            onEnterPortal: (s) => captured = s,
          ),
        ),
      );

      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Committee / Authority'), findsOneWidget);
      expect(find.text('Enter Student Portal'), findsOneWidget);

      await tester.tap(find.text('Committee / Authority'));
      await tester.pumpAndSettle();
      expect(find.text('Enter Committee Console'), findsOneWidget);

      final enterBtn = find.text('Enter Committee Console');
      await tester.ensureVisible(enterBtn);
      await tester.tap(enterBtn);
      await tester.pumpAndSettle();
      expect(captured?.isCommittee, isTrue);
      expect(captured?.committeeTier, 'Department');
    });
  });
}
