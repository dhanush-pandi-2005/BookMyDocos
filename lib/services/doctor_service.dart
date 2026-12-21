import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/doctor.dart';

/// Exception thrown when a simulated API operation fails.
class DoctorServiceException implements Exception {
  final String message;

  const DoctorServiceException(this.message);

  @override
  String toString() => message;
}

/// Simulates backend API calls using local JSON assets and artificial latency.
class DoctorService {
  static const String _doctorsAssetPath = 'assets/doctors.json';

  final AssetBundle _assetBundle;
  final Duration fetchDelay;
  final Duration bookingDelay;

  DoctorService({
    AssetBundle? assetBundle,
    this.fetchDelay = const Duration(milliseconds: 1200),
    this.bookingDelay = const Duration(milliseconds: 1200),
  }) : _assetBundle = assetBundle ?? rootBundle;

  /// Loads doctors from local JSON assets after simulating network latency.
  ///
  /// When [shouldFail] is true, throws a [DoctorServiceException] deterministically
  /// so the error and retry UI flow can be demonstrated and tested reliably.
  Future<List<Doctor>> fetchDoctors({bool shouldFail = false}) async {
    await Future<void>.delayed(fetchDelay);

    if (shouldFail) {
      throw const DoctorServiceException(
        'Unable to load doctors right now. Please check your connection and try again.',
      );
    }

    try {
      final String rawJson = await _assetBundle.loadString(_doctorsAssetPath);
      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map((dynamic item) => Doctor.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const DoctorServiceException(
        'Failed to parse doctor directory data. Please try again.',
      );
    }
  }

  /// Simulates submitting an appointment booking request to a server.
  Future<void> submitBooking({
    required int doctorId,
    required String date,
    required String time,
    required String patientName,
    required String phoneNumber,
    String reason = '',
    bool shouldFail = false,
  }) async {
    await Future<void>.delayed(bookingDelay);

    if (shouldFail) {
      throw const DoctorServiceException(
        'Could not complete your booking right now. Please try again.',
      );
    }
  }
}
