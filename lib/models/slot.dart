/// Represents an individual appointment time slot for a doctor.
class Slot {
  final String date; // ISO format: YYYY-MM-DD
  final String time; // 24-hour format: HH:mm
  final bool booked;

  const Slot({
    required this.date,
    required this.time,
    required this.booked,
  });

  /// Unique key for identifying a slot within a doctor's schedule.
  String get key => '${date}_$time';

  /// Returns a human-readable date string (e.g., "Tue, 05 Jan 2027").
  String get formattedDate => formatDisplayDate(date);

  /// Returns a human-readable 12-hour time string (e.g., "10:00 AM").
  String get formattedTime => formatDisplayTime(time);

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      date: json['date'] as String,
      time: json['time'] as String,
      booked: json['booked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'time': time,
      'booked': booked,
    };
  }

  Slot copyWith({
    String? date,
    String? time,
    bool? booked,
  }) {
    return Slot(
      date: date ?? this.date,
      time: time ?? this.time,
      booked: booked ?? this.booked,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Slot &&
        other.date == date &&
        other.time == time &&
        other.booked == booked;
  }

  @override
  int get hashCode => Object.hash(date, time, booked);
}

/// Formats an ISO date string (YYYY-MM-DD) into a readable label without external packages.
String formatDisplayDate(String isoDate) {
  final DateTime? parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;

  const List<String> weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final String weekday = weekdays[parsed.weekday - 1];
  final String day = parsed.day.toString().padLeft(2, '0');
  final String month = months[parsed.month - 1];
  return '$weekday, $day $month ${parsed.year}';
}

/// Formats a 24-hour time string (HH:mm) into 12-hour format (e.g., "04:00 PM").
String formatDisplayTime(String time24) {
  final List<String> parts = time24.split(':');
  if (parts.length != 2) return time24;

  final int? hour = int.tryParse(parts[0]);
  final int? minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || hour < 0 || hour > 23) {
    return time24;
  }

  final String period = hour >= 12 ? 'PM' : 'AM';
  final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final String paddedHour = hour12.toString().padLeft(2, '0');
  final String paddedMinute = minute.toString().padLeft(2, '0');
  return '$paddedHour:$paddedMinute $period';
}
