import 'package:material_ui/material_ui.dart';

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/slot.dart';
import '../services/doctor_service.dart';

/// Holds application state for doctors, filters, bookings, loading, and errors.
class DoctorProvider extends ChangeNotifier {
  static const List<String> specialties = <String>[
    'All',
    'Cardiology',
    'Dermatology',
    'Pediatrics',
    'Orthopedics',
    'General Medicine',
  ];

  final DoctorService _doctorService;

  List<Doctor> _doctors = <Doctor>[];
  final List<Appointment> _appointments = <Appointment>[];

  // Tracks slots booked during this session so reloads never erase bookings.
  final Set<String> _bookedSlotKeys = <String>{};

  bool _isLoading = false;
  bool _isBooking = false;
  String? _errorMessage;
  String? _bookingErrorMessage;
  String _searchQuery = '';
  String _selectedSpecialty = 'All';
  ThemeMode _themeMode = ThemeMode.light;
  bool _simulateNextFetchError = false;

  DoctorProvider({DoctorService? doctorService})
      : _doctorService = doctorService ?? DoctorService();

  List<Doctor> get doctors => List<Doctor>.unmodifiable(_doctors);
  List<Appointment> get appointments => List<Appointment>.unmodifiable(_appointments);
  bool get isLoading => _isLoading;
  bool get isBooking => _isBooking;
  String? get errorMessage => _errorMessage;
  String? get bookingErrorMessage => _bookingErrorMessage;
  String get searchQuery => _searchQuery;
  String get selectedSpecialty => _selectedSpecialty;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get simulateNextFetchError => _simulateNextFetchError;

  /// Doctors matching both the active search query and selected specialty.
  List<Doctor> get filteredDoctors {
    final String normalizedQuery = _searchQuery.trim().toLowerCase();

    return _doctors.where((Doctor doctor) {
      final bool matchesSpecialty = _selectedSpecialty == 'All' ||
          doctor.specialty.toLowerCase() == _selectedSpecialty.toLowerCase();

      final bool matchesName = normalizedQuery.isEmpty ||
          doctor.name.toLowerCase().contains(normalizedQuery);

      return matchesSpecialty && matchesName;
    }).toList();
  }

  /// Fetches the doctor list from the mock API while preserving session bookings.
  Future<void> loadDoctors({bool? forceError}) async {
    if (_isLoading) return;

    final bool shouldFail = forceError ?? _simulateNextFetchError;
    // Reset one-shot simulation flag so the Retry button recovers cleanly.
    if (forceError == null && _simulateNextFetchError) {
      _simulateNextFetchError = false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Doctor> loadedDoctors =
          await _doctorService.fetchDoctors(shouldFail: shouldFail);

      // Re-apply session bookings onto the freshly loaded doctor list.
      _doctors = loadedDoctors.map(_applySessionBookings).toList();
    } on DoctorServiceException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Something went wrong while loading doctors.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deterministic debug helper to demonstrate the error and retry UI state.
  Future<void> simulateApiFailure() async {
    await loadDoctors(forceError: true);
  }

  /// Toggles whether the next normal fetch should simulate a failure.
  void setSimulateNextFetchError(bool value) {
    _simulateNextFetchError = value;
    notifyListeners();
  }

  /// Updates the real-time doctor name search query.
  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates the selected specialty filter chip.
  void selectSpecialty(String specialty) {
    if (_selectedSpecialty == specialty) return;
    _selectedSpecialty = specialty;
    notifyListeners();
  }

  /// Clears both active search query and specialty filter.
  void clearFilters() {
    if (_searchQuery.isEmpty && _selectedSpecialty == 'All') return;
    _searchQuery = '';
    _selectedSpecialty = 'All';
    notifyListeners();
  }

  /// Returns the latest doctor object by [id], keeping slot state live.
  Doctor? getDoctorById(int id) {
    for (final Doctor doctor in _doctors) {
      if (doctor.id == id) return doctor;
    }
    return null;
  }

  /// Checks whether a specific slot is already booked (in mock data or this session).
  bool isSlotBooked(int doctorId, Slot slot) {
    final String key = _slotKey(doctorId, slot.date, slot.time);
    if (_bookedSlotKeys.contains(key)) return true;

    final Doctor? doctor = getDoctorById(doctorId);
    if (doctor == null) return slot.booked;

    for (final Slot currentSlot in doctor.slots) {
      if (currentSlot.date == slot.date && currentSlot.time == slot.time) {
        return currentSlot.booked;
      }
    }
    return slot.booked;
  }

  /// Clears any prior booking error message.
  void clearBookingError() {
    if (_bookingErrorMessage == null) return;
    _bookingErrorMessage = null;
    notifyListeners();
  }

  /// Validates and books an appointment slot, preventing duplicates and race conditions.
  ///
  /// Returns the created [Appointment] on success, or `null` if validation fails,
  /// the slot is already booked, or another submission is in flight.
  Future<Appointment?> bookSlot({
    required Doctor doctor,
    required Slot slot,
    required String patientName,
    required String phoneNumber,
    String reason = '',
  }) async {
    // Prevent duplicate submissions while a booking request is in progress.
    if (_isBooking) return null;

    final String trimmedName = patientName.trim();
    final String trimmedPhone = phoneNumber.trim();
    final String trimmedReason = reason.trim();

    if (trimmedName.isEmpty) {
      _bookingErrorMessage = 'Please enter the patient name.';
      notifyListeners();
      return null;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(trimmedPhone)) {
      _bookingErrorMessage = 'Please enter a valid 10-digit phone number.';
      notifyListeners();
      return null;
    }

    // Never allow booking an already booked slot.
    if (isSlotBooked(doctor.id, slot)) {
      _bookingErrorMessage =
          'This slot is already booked. Please choose another available time.';
      notifyListeners();
      return null;
    }

    _isBooking = true;
    _bookingErrorMessage = null;
    notifyListeners();

    try {
      await _doctorService.submitBooking(
        doctorId: doctor.id,
        date: slot.date,
        time: slot.time,
        patientName: trimmedName,
        phoneNumber: trimmedPhone,
        reason: trimmedReason,
      );

      // Re-check immediately before committing in case state changed mid-request.
      if (isSlotBooked(doctor.id, slot)) {
        _bookingErrorMessage =
            'This slot was just booked. Please select another slot.';
        return null;
      }

      final String key = _slotKey(doctor.id, slot.date, slot.time);
      _bookedSlotKeys.add(key);

      _doctors = _doctors.map((Doctor current) {
        if (current.id != doctor.id) return current;
        final List<Slot> updatedSlots = current.slots.map((Slot s) {
          if (s.date == slot.date && s.time == slot.time) {
            return s.copyWith(booked: true);
          }
          return s;
        }).toList();
        return current.copyWith(slots: updatedSlots);
      }).toList();

      final Appointment appointment = Appointment(
        id: 'APT-${DateTime.now().microsecondsSinceEpoch}',
        doctorId: doctor.id,
        doctorName: doctor.name,
        specialty: doctor.specialty,
        fee: doctor.fee,
        patientName: trimmedName,
        phoneNumber: trimmedPhone,
        reason: trimmedReason,
        date: slot.date,
        time: slot.time,
        bookedAt: DateTime.now(),
      );

      _appointments.insert(0, appointment);
      return appointment;
    } on DoctorServiceException catch (e) {
      _bookingErrorMessage = e.message;
      return null;
    } catch (_) {
      _bookingErrorMessage = 'Unable to confirm booking. Please try again.';
      return null;
    } finally {
      _isBooking = false;
      notifyListeners();
    }
  }

  /// Switches between light and dark themes.
  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Doctor _applySessionBookings(Doctor doctor) {
    if (_bookedSlotKeys.isEmpty) return doctor;

    final List<Slot> updatedSlots = doctor.slots.map((Slot slot) {
      final String key = _slotKey(doctor.id, slot.date, slot.time);
      if (_bookedSlotKeys.contains(key)) {
        return slot.copyWith(booked: true);
      }
      return slot;
    }).toList();

    return doctor.copyWith(slots: updatedSlots);
  }

  String _slotKey(int doctorId, String date, String time) {
    return '${doctorId}_${date}_$time';
  }
}
