// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
  });

  group('StatusBadge & LevelBadge', () {
    testWidgets('renders status and level badges with expected labels', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StatusBadge(status: 'Escalated'),
                LevelBadge(level: 'Institute'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Escalated'), findsOneWidget);
      expect(find.text('Institute'), findsOneWidget);
    });
  });
}
