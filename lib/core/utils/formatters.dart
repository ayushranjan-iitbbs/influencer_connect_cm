import 'package:intl/intl.dart';

class Money {
  static final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static String inr(num v) => _inr.format(v);

  /// 2015000 -> ₹20.15Cr  (Indian crore/lakh formatting)
  static String compactInr(num v) {
    if (v >= 10000000) return '₹${(v / 10000000).toStringAsFixed(2)}Cr';
    if (v >= 100000) return '₹${(v / 100000).toStringAsFixed(2)}L';
    if (v >= 1000) return '₹${(v / 1000).toStringAsFixed(1)}K';
    return '₹${v.toStringAsFixed(0)}';
  }
}

class Dates {
  static String pretty(DateTime d) => DateFormat('MMM d, yyyy').format(d);
}
