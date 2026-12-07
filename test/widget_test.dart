import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pulse_sense/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('login validates credentials and opens dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PulseSenseApp());
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'nurse');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect username or password.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'pulse123');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Nurse Maria Santos'), findsOneWidget);
    expect(find.text('Patient Monitoring'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('bottom navigation switches between all main sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PulseSenseApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'nurse');
    await tester.enterText(find.byType(TextFormField).at(1), 'pulse123');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alerts').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Sample patient events · not live sensor alerts'),
      findsOneWidget,
    );
    await tester.tap(find.text('Patients').last);
    await tester.pumpAndSettle();
    expect(find.text('Your assigned patient list'), findsOneWidget);
    await tester.tap(find.text('Logs').last);
    await tester.pumpAndSettle();
    expect(find.text('Care Logs'), findsOneWidget);
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    expect(find.text('Patient Monitoring'), findsOneWidget);

    await tester.tap(find.byTooltip('Account options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('caregiver action saves a log and resolves the alert', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PulseSenseApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'nurse');
    await tester.enterText(find.byType(TextFormField).at(1), 'pulse123');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alerts').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('BH-105').first);
    await tester.pumpAndSettle();
    expect(find.text('Patient Details'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Acknowledge Alert'));
    await tester.tap(find.text('Acknowledge Alert'));
    await tester.pumpAndSettle();
    expect(find.text('Alert Acknowledged'), findsOneWidget);

    await tester.ensureVisible(find.text('Record Action Taken'));
    await tester.tap(find.text('Record Action Taken'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Checked Vital Signs'));
    await tester.tap(find.text('Checked Vital Signs'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).last,
      'Patient stable after vital signs were checked.',
    );
    await tester.ensureVisible(find.text('Submit Log & Clear Alert'));
    await tester.tap(find.text('Submit Log & Clear Alert'));
    await tester.pumpAndSettle();

    expect(find.text('Alert Resolved'), findsOneWidget);
    await tester.tap(find.byTooltip('Close details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logs').last);
    await tester.pumpAndSettle();
    expect(find.text('Care Logs'), findsOneWidget);
    expect(find.textContaining('BH-105'), findsOneWidget);
    expect(
      find.textContaining('Patient stable after vital signs'),
      findsOneWidget,
    );
  });
}
