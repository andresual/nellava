import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _idrFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String toIDR(double amount) {
    try {
      return _idrFormatter.format(amount);
    } catch (e) {
      return 'Rp ${amount.toStringAsFixed(0)}';
    }
  }

  static String formatTimestamp(DateTime dateTime) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm:ss').format(dateTime.toLocal());
    } catch (e) {
      return dateTime.toIso8601String();
    }
  }
}
