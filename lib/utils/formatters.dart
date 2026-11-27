import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$ ',
    decimalDigits: 2,
  );

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _monthFormat = DateFormat('MMMM yyyy', 'pt_BR');
  static final DateFormat _monthShortFormat = DateFormat('MMM', 'pt_BR');
  static final DateFormat _shortDateFormat = DateFormat('dd/MM', 'pt_BR');
  static final DateFormat _dayFormat = DateFormat('EEEE', 'pt_BR');

  static String formatCurrency(double value) {
    return _currencyFormat.format(value);
  }

  static String formatCurrencyCompact(double value) {
    if (value.abs() >= 1000000) {
      return 'R\$ ${_compact(value / 1000000)}M';
    } else if (value.abs() >= 1000) {
      return 'R\$ ${_compact(value / 1000)}K';
    }
    return formatCurrency(value);
  }

  static String _compact(double value) {
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  /// Rótulo curto para eixos de gráfico: R$ 435 / R$ 1,7K / R$ 2,3M
  static String formatCurrencyAxis(double value) {
    if (value.abs() >= 1000) return formatCurrencyCompact(value);
    return 'R\$ ${value.round()}';
  }

  static String formatMonthShort(DateTime date) {
    return _monthShortFormat
        .format(date)
        .replaceAll('.', '')
        .capitalize();
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatMonth(DateTime date) {
    return _monthFormat.format(date).capitalize();
  }

  static String formatShortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }

  static String formatDay(DateTime date) {
    return _dayFormat.format(date).capitalize();
  }

  static String formatPeriod(DateTime inicio, DateTime fim) {
    if (inicio.year == fim.year && inicio.month == fim.month) {
      return formatMonth(inicio);
    }
    return '${formatShortDate(inicio)} - ${formatShortDate(fim)}';
  }

  static String getPeriodLabel(DateTime inicio, DateTime fim) {
    final diff = fim.difference(inicio).inDays;
    if (diff <= 7) return 'Esta semana';
    if (diff <= 31) return 'Este mês';
    if (diff <= 93) return 'Este trimestre';
    if (diff <= 366) return 'Este ano';
    return 'Período personalizado';
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension DateTimeExtension on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);
  DateTime get startOfWeek => subtract(Duration(days: weekday - 1)).startOfDay;
  DateTime get endOfWeek => add(Duration(days: 7 - weekday)).endOfDay;
  DateTime get startOfMonth => DateTime(year, month, 1);
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);
  DateTime get startOfYear => DateTime(year, 1, 1);
  DateTime get endOfYear => DateTime(year + 1, 1, 0, 23, 59, 59, 999);
}