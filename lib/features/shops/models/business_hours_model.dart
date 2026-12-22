import 'package:equatable/equatable.dart';

class DayHours extends Equatable {
  final String dayKey;
  final String dayLabel;
  final bool isOpen;
  final String? openTime;
  final String? closeTime;

  const DayHours({
    required this.dayKey,
    required this.dayLabel,
    required this.isOpen,
    this.openTime,
    this.closeTime,
  });

  factory DayHours.fromJson(
    String dayKey,
    String dayLabel,
    Map<String, dynamic>? json,
  ) {
    if (json == null) {
      return DayHours(
        dayKey: dayKey,
        dayLabel: dayLabel,
        isOpen: false,
        openTime: null,
        closeTime: null,
      );
    }

    final isOpen = json['isOpen'] is bool ? json['isOpen'] as bool : false;
    final rawOpen = json['openTime']?.toString().trim();
    final rawClose = json['closeTime']?.toString().trim();

    return DayHours(
      dayKey: dayKey,
      dayLabel: dayLabel,
      isOpen: isOpen,
      openTime: (isOpen && rawOpen != null && rawOpen.isNotEmpty)
          ? rawOpen
          : null,
      closeTime: (isOpen && rawClose != null && rawClose.isNotEmpty)
          ? rawClose
          : null,
    );
  }

  String get formattedHours {
    if (!isOpen) return 'Closed';
    if (openTime == null || closeTime == null) return 'Hours not set';
    return '${formatTo12Hour(openTime!)} – ${formatTo12Hour(closeTime!)}';
  }

  static String formatTo12Hour(String time24) {
    final parts = time24.split(':');
    if (parts.length != 2) return time24;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23) {
      return time24;
    }

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final paddedHour = displayHour.toString().padLeft(2, '0');
    final paddedMin = minute.toString().padLeft(2, '0');
    return '$paddedHour:$paddedMin $period';
  }

  @override
  List<Object?> get props => [dayKey, dayLabel, isOpen, openTime, closeTime];
}

class BusinessHoursModel extends Equatable {
  static const List<({String key, String label})> daysOrder = [
    (key: 'monday', label: 'Monday'),
    (key: 'tuesday', label: 'Tuesday'),
    (key: 'wednesday', label: 'Wednesday'),
    (key: 'thursday', label: 'Thursday'),
    (key: 'friday', label: 'Friday'),
    (key: 'saturday', label: 'Saturday'),
    (key: 'sunday', label: 'Sunday'),
  ];

  final List<DayHours> days;

  const BusinessHoursModel({required this.days});

  static BusinessHoursModel? fromJsonNullable(dynamic raw) {
    if (raw is! Map<String, dynamic> || raw.isEmpty) return null;

    final parsedDays = <DayHours>[];
    var hasAnyDay = false;

    for (final entry in daysOrder) {
      final dayRaw = raw[entry.key];
      if (dayRaw is Map<String, dynamic>) {
        hasAnyDay = true;
        parsedDays.add(DayHours.fromJson(entry.key, entry.label, dayRaw));
      } else {
        parsedDays.add(DayHours.fromJson(entry.key, entry.label, null));
      }
    }

    if (!hasAnyDay) return null;
    return BusinessHoursModel(days: parsedDays);
  }

  int get openDaysCount => days.where((d) => d.isOpen).length;

  String get summaryLabel {
    final openDays = days.where((d) => d.isOpen).toList();
    if (openDays.isEmpty) return 'Closed all week';
    final first = openDays.first;
    final timeStr =
        (first.openTime != null && first.closeTime != null)
            ? ' • ${first.formattedHours}'
            : '';
    return '${openDays.length}d open$timeStr';
  }

  @override
  List<Object?> get props => [days];
}
