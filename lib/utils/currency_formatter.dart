import 'package:intl/intl.dart';

final NumberFormat _rupiahFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Formats an integer [amount] into Indonesian Rupiah (e.g., `Rp 10.000.000`).
String formatRupiah(int amount) => _rupiahFormatter.format(amount);
