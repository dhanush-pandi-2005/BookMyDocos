import 'slot.dart';

/// Represents a doctor profile and their appointment schedule.
class Doctor {
  final int id;
  final String name;
  final String specialty;
  final int fee;
  final int experienceYears;
  final List<Slot> slots;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.fee,
    required this.experienceYears,
    required this.slots,
  });

  /// Consultation fee formatted in INR.
  String get formattedFee => '₹$fee';

  /// Total number of currently unbooked slots.
  int get availableSlotCount => slots.where((Slot slot) => !slot.booked).length;

  /// True when the doctor has not published any appointment slots.
  bool get hasNoSlots => slots.isEmpty;

  /// True when slots exist, but every slot has already been booked.
  bool get allSlotsBooked =>
      slots.isNotEmpty && slots.every((Slot slot) => slot.booked);

  /// Initials derived from the doctor's name (excluding "Dr." prefix).
  String get initials {
    final String cleaned = name.replaceFirst(
      RegExp(r'^Dr\.\s*', caseSensitive: false),
      '',
    );
    final List<String> parts = cleaned
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'DR';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Groups the doctor's slots by ISO date in chronological order.
  Map<String, List<Slot>> get slotsByDate {
    final Map<String, List<Slot>> grouped = <String, List<Slot>>{};
    final List<Slot> sortedSlots = List<Slot>.from(slots)
      ..sort((Slot a, Slot b) {
        final int dateComparison = a.date.compareTo(b.date);
        if (dateComparison != 0) return dateComparison;
        return a.time.compareTo(b.time);
      });

    for (final Slot slot in sortedSlots) {
      grouped.putIfAbsent(slot.date, () => <Slot>[]).add(slot);
    }
    return grouped;
  }

  factory Doctor.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawSlots = json['slots'] as List<dynamic>? ?? <dynamic>[];
    return Doctor(
      id: json['id'] as int,
      name: json['name'] as String,
      specialty: json['specialty'] as String,
      fee: json['fee'] as int,
      experienceYears: json['experienceYears'] as int,
      slots: rawSlots
          .map((dynamic item) => Slot.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'fee': fee,
      'experienceYears': experienceYears,
      'slots': slots.map((Slot slot) => slot.toJson()).toList(),
    };
  }

  Doctor copyWith({
    int? id,
    String? name,
    String? specialty,
    int? fee,
    int? experienceYears,
    List<Slot>? slots,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      fee: fee ?? this.fee,
      experienceYears: experienceYears ?? this.experienceYears,
      slots: slots ?? this.slots,
    );
  }
}
