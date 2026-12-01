import 'package:intl/intl.dart';

abstract final class Money {
  static String sol(num amount) {
    final isWhole = amount == amount.roundToDouble();
    final formatter = NumberFormat(
      isWhole ? '#,##0' : '#,##0.00',
      'es_PE',
    );
    return 'S/ ${formatter.format(amount)}';
  }

  static int round5(num value) {
    return (value / 5).round() * 5;
  }
}
