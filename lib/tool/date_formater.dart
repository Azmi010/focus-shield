import 'package:intl/intl.dart';

class DateFormater {
  static DateFormat get dMYHi {
    return DateFormat('dd MMMM yyyy hh:mm', 'id');
  }

  // ignore: non_constant_identifier_names
  static DateFormat get YmdHi {
    return DateFormat('yyyy-MM-dd hh:mm');
  }

  static DateFormat get ymd {
    return DateFormat('yyyy-MM-dd');
  }

  static DateFormat get dMYFull {
    return DateFormat('dd MMMM yyyy hh:mm', 'id');
  }

  static DateFormat get dmY {
    return DateFormat('dd/MM/yy');
  }

  static DateFormat get dmYHi {
    return DateFormat('dd/MM/yy hh:mm', 'id');
  }

  static DateFormat get dMY {
    return DateFormat('dd MMMM yyyy', 'id');
  }
}

final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

String calculateDate(
  DateTime date, {
  bool withTime = true,
  bool isShorten = false,
}) {
  final now = DateTime.now();
  final diff = DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime(now.year, now.month, now.day));

  final time = DateFormat('hh:mm', 'id').format(date);

  if (diff.inDays == 0) {
    return 'Hari ini, $time';
  }

  if (diff.inDays == -1) {
    return 'Kemarin, $time';
  }

  if (diff.inDays == 1) {
    return 'Besok, $time';
  }

  if (diff.inDays == 2) {
    return 'Lusa, $time';
  }

  if (diff.inDays > -7) {
    return "${days[date.weekday - 1]}, $time";
  }

  String dateString = DateFormat('dd MMMM yyyy', 'id').format(date);

  if (isShorten) {
    dateString = DateFormat('dd/MM/yyyy', 'id').format(date);
  }

  if (withTime) {
    dateString += " • ${DateFormat('hh:mm', 'id').format(date)}";
  }

  return dateString;
}

String calculateTimeAgo(DateTime date) {
  final nowUtc = DateTime.now().toUtc();
  final dateUtc = date.toUtc();
  final diff = nowUtc.difference(dateUtc);

  if (diff.isNegative) {
    return 'Sekarang';
  }

  if (diff.inSeconds < 60) {
    return 'Sekarang';
  }

  if (diff.inMinutes < 60) {
    return '${diff.inMinutes} menit yang lalu';
  }

  if (diff.inHours < 24) {
    return '${diff.inHours} jam yang lalu';
  }

  if (diff.inDays == 1) {
    return 'Kemarin';
  }

  if (diff.inDays < 7) {
    return '${diff.inDays} hari yang lalu';
  }

  if (diff.inDays < 30) {
    final weeks = (diff.inDays / 7).floor();
    return '$weeks minggu yang lalu';
  }

  if (diff.inDays < 365) {
    final months = (diff.inDays / 30).floor();
    return '$months bulan yang lalu';
  }

  final years = (diff.inDays / 365).floor();
  return '$years tahun yang lalu';
}
