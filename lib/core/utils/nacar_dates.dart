class NacarClock {
  const NacarClock([DateTime Function()? nowProvider])
      : _nowProvider = nowProvider;

  final DateTime Function()? _nowProvider;

  DateTime now() => _nowProvider != null ? _nowProvider() : DateTime.now();

  DateTime get today {
    final n = now();
    return DateTime(n.year, n.month, n.day);
  }
}

abstract final class NacarDates {
  static const List<String> dowShort = [
    'dom',
    'lun',
    'mar',
    'mié',
    'jue',
    'vie',
    'sáb',
  ];

  static const List<String> dowLong = [
    'domingo',
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
  ];

  static const List<String> monthShort = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'set',
    'oct',
    'nov',
    'dic',
  ];

  static const List<String> monthLong = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'setiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static String pad2(int n) => n.toString().padLeft(2, '0');

  static String toIso(DateTime d) =>
      '${d.year}-${pad2(d.month)}-${pad2(d.day)}';

  static DateTime fromIso(String s) {
    final parts = s.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static DateTime nonSunday(DateTime d) =>
      d.weekday == DateTime.sunday ? addDays(d, 1) : d;

  static int jsDayIndex(DateTime d) => d.weekday % 7;

  static String dowShortFor(DateTime d) => dowShort[jsDayIndex(d)];

  static String dowLongFor(DateTime d) => dowLong[jsDayIndex(d)];

  static String monthShortFor(DateTime d) => monthShort[d.month - 1];

  static String monthLongFor(DateTime d) => monthLong[d.month - 1];

  static String formatShort(String isoDate) {
    final d = fromIso(isoDate);
    return '${dowShortFor(d)} ${d.day} ${monthShortFor(d)}';
  }

  static String formatLong(String isoDate) {
    final d = fromIso(isoDate);
    return '${dowLongFor(d)} ${d.day} de ${monthLongFor(d)}';
  }

  static String formatMonthYear(DateTime d) {
    return '${monthLongFor(d)} ${d.year}';
  }

  static String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  static String hm(int minutes) =>
      '${pad2(minutes ~/ 60)}:${pad2(minutes % 60)}';

  static int toMin(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }

  static int daysFrom(String isoDate, DateTime today) {
    final d = fromIso(isoDate);
    final t = DateTime(today.year, today.month, today.day);
    return (d.difference(t).inHours / 24).round();
  }

  static String relativeLabel(String isoDate, DateTime today) {
    final n = daysFrom(isoDate, today);
    if (n == 0) return 'hoy';
    if (n == 1) return 'mañana';
    if (n == -1) return 'ayer';
    if (n > 1) return 'en $n días';
    if (n > -14) return 'hace ${-n} días';
    if (n > -60) return 'hace ${(-n / 7).round()} semanas';
    return 'hace ${(-n / 30).round()} meses';
  }
}
