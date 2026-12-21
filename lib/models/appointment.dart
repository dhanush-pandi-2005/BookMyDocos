import 'slot.dart';

/// Represents a confirmed appointment booked during the current app session.
class Appointment {
  final String id;
  final int doctorId;
  final String doctorName;
  final String specialty;
  final int fee;
  final String patientName;
  final String phoneNumber;
  final String reason;
  final String date;
  final String time;
  final DateTime bookedAt;
  final String status;

  const Appointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.fee,
    required this.patientName,
    required this.phoneNumber,
    required this.reason,
    required this.date,
    required this.time,
    required this.bookedAt,
    this.status = 'Confirmed',
  });

  /// Consultation fee formatted in INR.
  String get formattedFee => '₹$fee';

  /// Human-readable appointment date.
  String get formattedDate => formatDisplayDate(date);

  /// Human-readable appointment time.
  String get formattedTime => formatDisplayTime(time);

  /// Composite key matching the slot inside DoctorProvider.
  String get slotKey => '${doctorId}_${date}_$time';
}
