import 'dart:convert';

import 'package:bookmydoc/main.dart';
import 'package:bookmydoc/providers/doctor_provider.dart';
import 'package:bookmydoc/services/doctor_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const String _widgetTestDoctorsJson = '''
[
  {
    "id": 1,
    "name": "Dr. Ananya Reddy",
    "specialty": "Cardiology",
    "fee": 800,
    "experienceYears": 12,
    "slots": [
      {"date": "2027-01-05", "time": "10:00", "booked": false},
      {"date": "2027-01-05", "time": "10:30", "booked": true},
      {"date": "2027-01-06", "time": "16:00", "booked": false}
    ]
  },
  {
    "id": 4,
    "name": "Dr. Suresh Kumar",
    "specialty": "Orthopedics",
    "fee": 900,
    "experienceYears": 20,
    "slots": [
      {"date": "2027-01-08", "time": "14:00", "booked": true},
      {"date": "2027-01-08", "time": "14:30", "booked": true}
    ]
  },
  {
    "id": 5,
    "name": "Dr. Farah Khan",
    "specialty": "Cardiology",
    "fee": 1000,
    "experienceYears": 18,
    "slots": [
      {"date": "2027-01-05", "time": "15:00", "booked": false}
    ]
  },
  {
    "id": 6,
    "name": "Dr. Kiran Patel",
    "specialty": "General Medicine",
    "fee": 400,
    "experienceYears": 6,
    "slots": []
  }
]
''';

class _TestAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List bytes =
        Uint8List.fromList(utf8.encode(_widgetTestDoctorsJson));
    return ByteData.view(bytes.buffer);
  }
}

DoctorProvider _createTestProvider() {
  return DoctorProvider(
    doctorService: DoctorService(
      assetBundle: _TestAssetBundle(),
      fetchDelay: Duration.zero,
      bookingDelay: Duration.zero,
    ),
  );
}

void main() {
  testWidgets('shows front logo loading screen then transitions to home',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.loadDoctors();

    await tester.pumpWidget(BookMyDocApp(provider: provider));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('BookMyDOC', findRichText: true), findsOneWidget);
    expect(find.text('Loading specialists...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Find your doctor'), findsOneWidget);
  });

  testWidgets('supports search, specialty filtering, and combined empty state',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.loadDoctors();

    await tester.pumpWidget(BookMyDocApp(provider: provider, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('Find your doctor'), findsOneWidget);
    expect(find.text('Dr. Ananya Reddy'), findsOneWidget);
    expect(find.text('Dr. Farah Khan'), findsOneWidget);

    // Filter by Cardiology specialty.
    await tester.tap(find.text('Cardiology').first);
    await tester.pumpAndSettle();

    expect(find.text('Dr. Ananya Reddy'), findsOneWidget);
    expect(find.text('Dr. Farah Khan'), findsOneWidget);
    expect(find.text('Dr. Suresh Kumar'), findsNothing);

    // Combine with search query.
    await tester.enterText(find.byType(TextField), 'farah');
    await tester.pumpAndSettle();

    expect(find.text('Dr. Farah Khan'), findsOneWidget);
    expect(find.text('Dr. Ananya Reddy'), findsNothing);

    // Non-matching search shows empty state.
    await tester.enterText(find.byType(TextField), 'unknown');
    await tester.pumpAndSettle();

    expect(find.text('No matching doctors found'), findsOneWidget);
  });

  testWidgets('shows friendly empty state for doctors with no slots',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.loadDoctors();

    await tester.pumpWidget(BookMyDocApp(provider: provider, showSplash: false));
    await tester.pumpAndSettle();

    final Finder kiranFinder = find.text('Dr. Kiran Patel');
    await tester.scrollUntilVisible(kiranFinder, 300);
    await tester.tap(kiranFinder);
    await tester.pumpAndSettle();

    expect(find.text('No slots available yet'), findsOneWidget);
  });

  testWidgets('shows message and prevents tapping when all slots are booked',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.loadDoctors();

    await tester.pumpWidget(BookMyDocApp(provider: provider, showSplash: false));
    await tester.pumpAndSettle();

    final Finder sureshFinder = find.text('Dr. Suresh Kumar');
    await tester.scrollUntilVisible(sureshFinder, 300);
    await tester.tap(sureshFinder);
    await tester.pumpAndSettle();

    expect(find.text('All slots are currently booked'), findsOneWidget);

    // Tapping a booked slot should NOT open the booking sheet.
    await tester.tap(find.text('02:00 PM'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Appointment'), findsNothing);
  });

  testWidgets('validates patient form, books slot, disables it, and shows success',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.loadDoctors();

    await tester.pumpWidget(BookMyDocApp(provider: provider, showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dr. Ananya Reddy'));
    await tester.pumpAndSettle();

    // Tap already booked slot: should not open bottom sheet.
    await tester.tap(find.text('10:30 AM'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Appointment'), findsNothing);

    // Tap available slot.
    await tester.tap(find.text('10:00 AM'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Appointment'), findsOneWidget);

    // Submit empty form to trigger validation errors.
    final Finder confirmButton = find.textContaining('Confirm Booking');
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(find.text('Patient name is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);

    // Whitespace-only name and short phone should still fail validation.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Patient Name *'),
      '   ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number *'),
      '12345',
    );
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(find.text('Patient name is required'), findsOneWidget);
    expect(
      find.text('Enter a valid 10-digit numeric phone number'),
      findsOneWidget,
    );

    // Enter valid patient details and confirm booking.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Patient Name *'),
      'Kavya Menon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number *'),
      '9876543210',
    );
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    // Verify Booking Success screen.
    expect(find.text('Appointment Confirmed!'), findsOneWidget);
    expect(find.text('Kavya Menon'), findsOneWidget);
    expect(find.text('Dr. Ananya Reddy'), findsOneWidget);

    // Navigate back to Doctor Details and verify slot is immediately booked.
    await tester.ensureVisible(find.text('Back to Doctor Details'));
    await tester.tap(find.text('Back to Doctor Details'));
    await tester.pumpAndSettle();

    // Tapping the newly booked 10:00 AM slot should no longer open booking sheet.
    await tester.tap(find.text('10:00 AM'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Appointment'), findsNothing);
  });

  testWidgets('displays error state on API failure and recovers on retry',
      (WidgetTester tester) async {
    final DoctorProvider provider = _createTestProvider();
    await provider.simulateApiFailure();

    await tester.pumpWidget(BookMyDocApp(provider: provider, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.text('Could not load doctors'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Ananya Reddy'), findsOneWidget);
  });
}
