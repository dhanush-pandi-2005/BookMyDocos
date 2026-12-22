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

  /// Returns a compact readable date string (e.g., "Tue, 05 Jan 2027").
  String get formattedDate => formatDisplayDate(date);

  /// Returns a clean date string without weekday (e.g., "5 January 2027").
  String get formattedMediumDate => formatMediumDisplayDate(date);

  /// Returns a full date string with weekday (e.g., "Tuesday, 5 January 2027").
  String get formattedLongDate => formatLongDisplayDate(date);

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

const List<String> _shortWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _fullWeekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortMonths = <String>[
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

const List<String> _fullMonths = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Formats an ISO date string (YYYY-MM-DD) into a compact label (e.g., "Tue, 05 Jan 2027").
String formatDisplayDate(String isoDate) {
  final DateTime? parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;

  final String weekday = _shortWeekdays[parsed.weekday - 1];
  final String day = parsed.day.toString().padLeft(2, '0');
  final String month = _shortMonths[parsed.month - 1];
  return '$weekday, $day $month ${parsed.year}';
}

/// Formats an ISO date string into a clean medium label (e.g., "5 January 2027").
String formatMediumDisplayDate(String isoDate) {
  final DateTime? parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;

  final String month = _fullMonths[parsed.month - 1];
  return '${parsed.day} $month ${parsed.year}';
}

/// Formats an ISO date string into a full label (e.g., "Tuesday, 5 January 2027").
String formatLongDisplayDate(String isoDate) {
  final DateTime? parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;

  final String weekday = _fullWeekdays[parsed.weekday - 1];
  final String month = _fullMonths[parsed.month - 1];
  return '$weekday, ${parsed.day} $month ${parsed.year}';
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
