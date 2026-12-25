import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension Translate on BuildContext {
  /// Looks up [key]; the widget rebuilds when the language changes.
  String t(String key, [Map<String, String>? values]) =>
      key.tr(context: this, namedArgs: values);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}

/// Dates, times and money, always with the digits 0-9 so a time looks the same
/// in a list, on a button and in a message from the venue.
class Formats {
  Formats(BuildContext context)
      : _lang = Localizations.localeOf(context).languageCode;

  /// Currency of trainings, which the server does not send with the price.
  static String trainingCurrency = 'EGP';

  final String _lang;

  bool get _ar => _lang == 'ar';

  String _date(String pattern, DateTime date) =>
      latinDigits(DateFormat(pattern, _lang).format(date));

  String time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minutes = date.minute.toString().padLeft(2, '0');
    final suffix =
        _ar ? (date.hour < 12 ? 'ص' : 'م') : (date.hour < 12 ? 'AM' : 'PM');
    return '$hour:$minutes $suffix';
  }

  String timeRange(DateTime from, DateTime to) => '${time(from)} – ${time(to)}';

  /// Formats "17:30" or "17:30:00"; returns null when there is no time.
  String? clock(String? value) {
    final parts = value?.split(':');
    final hour = int.tryParse(parts?.first ?? '');
    if (parts == null || parts.length < 2 || hour == null) return null;
    return time(DateTime(2000, 1, 1, hour, int.tryParse(parts[1]) ?? 0));
  }

  String weekday(DateTime date) => _date('EEE', date);

  String day(DateTime date) => _date('d', date);

  String month(DateTime date) => _date('MMM', date);

  String fullDay(DateTime date) =>
      _date(_ar ? 'EEEE، d MMMM' : 'EEEE, d MMMM', date);

  String currency(String code) => !_ar
      ? code
      : switch (code) {
          'EGP' => 'ج.م',
          'QAR' => 'ر.ق',
          'SAR' => 'ر.س',
          _ => code
        };

  String money(num amount, String code) {
    final whole = amount == amount.roundToDouble();
    final number =
        NumberFormat(whole ? '#,##0' : '#,##0.00', 'en').format(amount);
    return '$number ${currency(code)}';
  }

  String duration(int minutes) {
    final hours = minutes ~/ 60, rest = minutes % 60;
    if (!_ar) {
      return [if (hours > 0) '$hours h', if (rest > 0) '$rest min'].join(' ');
    }
    final h = switch (hours) {
      0 => '',
      1 => 'ساعة',
      2 => 'ساعتان',
      < 11 => '$hours ساعات',
      _ => '$hours ساعة'
    };
    if (rest == 0) return h;
    final m = rest == 30 && hours > 0 ? 'نصف' : '$rest دقيقة';
    return h.isEmpty ? m : '$h و$m';
  }

  static String latinDigits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩]'),
      (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0x0660 + 0x30));
}

/// Whether a level, age group or gender from the server leaves nobody out.
bool isForEveryone(String? value) => const {
      'all',
      'both',
      'any',
      'any_level',
      'all_levels',
      'الكل'
    }.contains(value?.trim().toLowerCase().replaceAll(' ', '_'));
