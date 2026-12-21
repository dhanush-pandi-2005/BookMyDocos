import 'dart:convert';

import 'package:bookmydoc/models/appointment.dart';
import 'package:bookmydoc/models/doctor.dart';
import 'package:bookmydoc/models/slot.dart';
import 'package:bookmydoc/providers/doctor_provider.dart';
import 'package:bookmydoc/services/doctor_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const String _mockDoctorsJson = '''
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
    "id": 2,
    "name": "Dr. Rahul Verma",
    "specialty": "Dermatology",
    "fee": 600,
    "experienceYears": 8,
    "slots": [
      {"date": "2027-01-05", "time": "11:00", "booked": false},
      {"date": "2027-01-05", "time": "11:30", "booked": false},
      {"date": "2027-01-07", "time": "09:30", "booked": true}
    ]
  },
  {
    "id": 3,
    "name": "Dr. Meera Iyer",
    "specialty": "Pediatrics",
    "fee": 500,
    "experienceYears": 15,
    "slots": [
      {"date": "2027-01-06", "time": "09:00", "booked": false},
      {"date": "2027-01-06", "time": "09:30", "booked": false}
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
      {"date": "2027-01-05", "time": "15:00", "booked": false},
      {"date": "2027-01-07", "time": "15:30", "booked": false}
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

class FakeAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List bytes = Uint8List.fromList(utf8.encode(_mockDoctorsJson));
    return ByteData.view(bytes.buffer);
  }
}

void main() {
  late DoctorProvider provider;

  setUp(() {
    final DoctorService service = DoctorService(
      assetBundle: FakeAssetBundle(),
      fetchDelay: Duration.zero,
      bookingDelay: Duration.zero,
    );
    provider = DoctorProvider(doctorService: service);
  });

  group('Doctor loading & API error/retry', () {
    test('loads all doctors from local JSON mock service', () async {
      await provider.loadDoctors();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.doctors.length, 6);
    });

    test('sets error message on simulated API failure and recovers on retry',
        () async {
      await provider.simulateApiFailure();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.doctors, isEmpty);

      // Retry should recover cleanly.
      await provider.loadDoctors();

      expect(provider.errorMessage, isNull);
      expect(provider.doctors.length, 6);
    });
  });

  group('Search & specialty filtering', () {
    setUp(() async {
      await provider.loadDoctors();
    });

    test('filters doctors by name case-insensitively', () {
      provider.updateSearchQuery('ananya');

      expect(provider.filteredDoctors.length, 1);
      expect(provider.filteredDoctors.first.name, 'Dr. Ananya Reddy');
    });

    test('filters doctors by specialty', () {
      provider.selectSpecialty('Cardiology');

      expect(provider.filteredDoctors.length, 2);
      expect(
        provider.filteredDoctors.every((Doctor d) => d.specialty == 'Cardiology'),
        isTrue,
      );
    });

    test('applies search query and specialty filter simultaneously', () {
      provider.selectSpecialty('Cardiology');
      provider.updateSearchQuery('farah');

      expect(provider.filteredDoctors.length, 1);
      expect(provider.filteredDoctors.first.name, 'Dr. Farah Khan');

      // Non-matching combination returns empty list.
      provider.updateSearchQuery('rahul');
      expect(provider.filteredDoctors, isEmpty);
    });

    test('clearFilters resets both search query and specialty', () {
      provider.selectSpecialty('Dermatology');
      provider.updateSearchQuery('verma');
      provider.clearFilters();

      expect(provider.searchQuery, isEmpty);
      expect(provider.selectedSpecialty, 'All');
      expect(provider.filteredDoctors.length, 6);
    });
  });

  group('Doctor slot edge cases', () {
    setUp(() async {
      await provider.loadDoctors();
    });

    test('identifies doctor with no slots', () {
      final Doctor? kiran = provider.getDoctorById(6);

      expect(kiran, isNotNull);
      expect(kiran!.hasNoSlots, isTrue);
      expect(kiran.allSlotsBooked, isFalse);
      expect(kiran.availableSlotCount, 0);
    });

    test('identifies doctor with all slots booked', () {
      final Doctor? suresh = provider.getDoctorById(4);

      expect(suresh, isNotNull);
      expect(suresh!.hasNoSlots, isFalse);
      expect(suresh.allSlotsBooked, isTrue);
      expect(suresh.availableSlotCount, 0);
    });
  });

  group('Appointment booking & duplicate prevention', () {
    setUp(() async {
      await provider.loadDoctors();
    });

    test('books an available slot and persists state across reloads', () async {
      final Doctor doctor = provider.getDoctorById(1)!;
      final Slot slot = doctor.slots.firstWhere((Slot s) => !s.booked);

      final Appointment? appointment = await provider.bookSlot(
        doctor: doctor,
        slot: slot,
        patientName: 'Priya Sharma',
        phoneNumber: '9876543210',
        reason: 'Routine checkup',
      );

      expect(appointment, isNotNull);
      expect(provider.appointments.length, 1);
      expect(provider.isSlotBooked(doctor.id, slot), isTrue);

      // Reload data from mock JSON and verify booking stays preserved.
      await provider.loadDoctors();
      expect(provider.isSlotBooked(doctor.id, slot), isTrue);
    });

    test('prevents booking an already booked slot', () async {
      final Doctor doctor = provider.getDoctorById(1)!;
      final Slot bookedSlot = doctor.slots.firstWhere((Slot s) => s.booked);

      final Appointment? result = await provider.bookSlot(
        doctor: doctor,
        slot: bookedSlot,
        patientName: 'Arjun Nair',
        phoneNumber: '9876543210',
      );

      expect(result, isNull);
      expect(provider.bookingErrorMessage, isNotNull);
      expect(provider.appointments, isEmpty);
    });

    test('rejects invalid patient name and phone number', () async {
      final Doctor doctor = provider.getDoctorById(2)!;
      final Slot slot = doctor.slots.firstWhere((Slot s) => !s.booked);

      final Appointment? whitespaceName = await provider.bookSlot(
        doctor: doctor,
        slot: slot,
        patientName: '   ',
        phoneNumber: '9876543210',
      );
      expect(whitespaceName, isNull);
      expect(provider.bookingErrorMessage, isNotNull);

      final Appointment? shortPhone = await provider.bookSlot(
        doctor: doctor,
        slot: slot,
        patientName: 'Ravi Kumar',
        phoneNumber: '12345',
      );
      expect(shortPhone, isNull);
      expect(provider.bookingErrorMessage, isNotNull);
      expect(provider.appointments, isEmpty);
    });
  });

  group('Slot formatting helpers', () {
    test('formats ISO dates and 24-hour times cleanly', () {
      expect(formatDisplayDate('2027-01-05'), 'Tue, 05 Jan 2027');
      expect(formatDisplayTime('09:30'), '09:30 AM');
      expect(formatDisplayTime('16:00'), '04:00 PM');
    });
  });
}
