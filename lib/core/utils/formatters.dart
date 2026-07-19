import 'package:intl/intl.dart';

class AppFormat {
  AppFormat._();

  static final _currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  static final _dateTime = DateFormat('MMM d, y • h:mm a');
  static final _quantity = NumberFormat.decimalPattern();

  static String currency(double value) => _currency.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());
  static String quantity(double value) => _quantity.format(value);
}
