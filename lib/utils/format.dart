import 'package:intl/intl.dart';

String formatDuration(Duration d) {
  // ignore: prefer_function_declarations_over_variables
  final two = (int n) => n.toString().padLeft(2, '0');
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

String formatDay(DateTime dt) {
  // Muestra fecha corta tipo 2025-08-24 o "24/08/2025"
  return DateFormat('yyyy-MM-dd').format(dt);
}
