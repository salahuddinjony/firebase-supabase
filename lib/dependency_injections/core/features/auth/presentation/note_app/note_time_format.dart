/// Compact, human-readable timestamps for note list rows (no [intl] dependency).
String? formatNoteTimestampLine({
  required String? updatedAt,
  required String? createdAt,
}) {
  final updatedTrim = updatedAt?.trim() ?? '';
  final hasUpdated = updatedTrim.isNotEmpty;
  final raw = hasUpdated ? updatedTrim : (createdAt?.trim() ?? '');
  if (raw.isEmpty) return null;

  final formatted = _formatLocalDateTime(raw);
  if (formatted == null) return null;
  return hasUpdated ? 'Updated · $formatted' : 'Added · $formatted';
}

String? _formatLocalDateTime(String iso) {
  final dt = DateTime.tryParse(iso);
  if (dt == null) return null;
  final local = dt.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;

  String clock() {
    var h = local.hour;
    final m = local.minute.toString().padLeft(2, '0');
    final am = h >= 12 ? 'PM' : 'AM';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$m $am';
  }

  if (daysAgo == 0) return 'Today, ${clock()}';
  if (daysAgo == 1) return 'Yesterday, ${clock()}';

  const mon = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final monStr = mon[local.month - 1];
  if (local.year == now.year) {
    return '$monStr ${local.day}, ${clock()}';
  }
  return '$monStr ${local.day}, ${local.year} · ${clock()}';
}

/// One line with weekday, for note preview / detail screens.
String? formatDetailTimestamp(String? iso) {
  if (iso == null || iso.trim().isEmpty) return null;
  final local = DateTime.tryParse(iso.trim())?.toLocal();
  if (local == null) return null;

  const weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const mon = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  var h = local.hour;
  final m = local.minute.toString().padLeft(2, '0');
  final am = h >= 12 ? 'PM' : 'AM';
  h = h % 12;
  if (h == 0) h = 12;

  final w = weekdays[local.weekday - 1];
  final monStr = mon[local.month - 1];
  return '$w, $monStr ${local.day}, ${local.year} · $h:$m $am';
}
